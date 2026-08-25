extends CharacterBackend
class_name CloudBackend

## OpenRouter(OpenAI 호환) API 기반 클라우드 추론 백엔드
##
## API 키 우선순위:
##   1) 프로젝트 루트의 api_keys.cfg 파일 (.gitignore 처리됨) — 키만 한 줄 적으면 됨
##   2) 환경 변수 OPENROUTER_API_KEY
##   3) 아래 @export api_key (Inspector 직접 입력 — 커밋하지 말 것)

const _ENDPOINT: String = "https://openrouter.ai/api/v1/chat/completions"
const _KEY_FILE: String = "res://api_keys.cfg"
const _MAX_RETRIES: int = 3

## 최후 수단 — Inspector에 직접 입력 시 커밋 전 반드시 비울 것
@export var api_key: String = ""
## 사용할 모델 ID
@export var model: String = "nvidia/nemotron-3-ultra-550b-a55b:free"
## 최대 응답 토큰 수.
## 에러 로그에 finish_reason=length가 뜨면 이 값을 높이거나,
## CharacterAIConfig.system_prompt에 '답변은 2~3문장으로 짧게 유지해' 같은 지시를 추가하세요.
@export var max_tokens: int = 1200
## 이미 등장한 토큰의 빈도에 비례해 재등장 확률을 낮춘다 (반복 루프 방지).
## 0.0이면 비활성, 1.0이 일반적인 권장값. OpenAI 호환 API에서 지원.
@export var frequency_penalty: float = 0.8

var _http: HTTPRequest
## 성공 확정된 대화만 보관 — 재시도 중에는 추가하지 않는다
var _history: Array[Dictionary] = []
## API 전송용 메시지 (컨텍스트 포함)
var _last_user_message: String = ""
## 히스토리 저장용 메시지 (순수 플레이어 텍스트)
var _last_raw_user_message: String = ""
var _retry_count: int = 0
## _ready()에서 한 번만 resolve해 캐싱 — 매 요청마다 파일 I/O를 피한다
var _api_key_cached: String = ""

func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)
	_api_key_cached = _resolve_api_key()

## 메시지를 API에 전달한다 — raw_message는 히스토리에 저장할 컨텍스트 없는 순수 플레이어 텍스트
func say(message: String, raw_message: String = "") -> void:
	_last_user_message = message
	_last_raw_user_message = raw_message if raw_message != "" else message
	_retry_count = 0
	_send_request()

## 대화 기록을 초기화한다
func reset() -> void:
	_history.clear()

func get_model_name() -> String:
	return model

func _send_request() -> void:
	var messages: Array = [{"role": "system", "content": system_prompt}]
	messages.append_array(_history)
	messages.append({"role": "user", "content": _last_user_message})

	var body := JSON.stringify({
		"model": model,
		"messages": messages,
		"max_tokens": max_tokens,
		"frequency_penalty": frequency_penalty,
	})

	var headers := PackedStringArray([
		"Authorization: Bearer " + _api_key_cached,
		"Content-Type: application/json",
	])

	_http.request(_ENDPOINT, headers, HTTPClient.METHOD_POST, body)

func _on_request_completed(
	_result: int,
	response_code: int,
	_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	if response_code == 200:
		var json := JSON.new()
		if json.parse(body.get_string_from_utf8()) != OK:
			push_error("CloudBackend: JSON 파싱 실패")
			request_failed.emit("응답을 해석하지 못했어요. 다시 말을 걸어주세요.")
			return
		var data: Dictionary = json.get_data()
		# 200이어도 본문에 error 필드가 있으면 업스트림 오류 — 재시도한다
		if data.has("error"):
			var err_code: int = data.get("error", {}).get("code", 0)
			var err_msg: String = data.get("error", {}).get("message", "")
			push_error("CloudBackend: 업스트림 오류 %d — %s" % [err_code, err_msg])
			if _retry_count < _MAX_RETRIES:
				_retry_count += 1
				await get_tree().create_timer(5.0).timeout
				_send_request()
			else:
				request_failed.emit("서버가 일시적으로 응답하지 않아요. 잠시 후 다시 말을 걸어주세요.")
			return
		var choices: Array = data.get("choices", [])
		if choices.is_empty():
			push_error("CloudBackend: 응답에 choices 없음 — %s" % body.get_string_from_utf8())
			request_failed.emit("응답을 해석하지 못했어요. 다시 말을 걸어주세요.")
			return
		var content: Variant = choices[0].get("message", {}).get("content", null)
		if not content is String:
			var finish_reason: String = str(choices[0].get("finish_reason", "unknown"))
			var usage: Dictionary = data.get("usage", {})
			push_error(
				"CloudBackend: content null — finish_reason=%s | choices[0]=%s | usage=%s" % [
					finish_reason, JSON.stringify(choices[0]), JSON.stringify(usage)
				]
			)
			if finish_reason == "length":
				request_failed.emit("응답이 너무 길어 잘렸어요. 다시 말을 걸어주세요.")
			else:
				request_failed.emit("응답을 받지 못했어요. 다시 말을 걸어주세요.")
			return
		var reply: String = content
		# 히스토리에는 컨텍스트 없는 순수 플레이어 텍스트만 저장
		# → 이전 턴의 감정상태·기억·로어가 히스토리에 누적되어 토큰 낭비·AI 혼선을 일으키지 않는다
		_history.append({"role": "user", "content": _last_raw_user_message})
		_history.append({"role": "assistant", "content": reply})
		response_finished.emit(reply)
		return

	if response_code == 429:
		if _retry_count < _MAX_RETRIES:
			_retry_count += 1
			var wait_sec: int = _parse_retry_after(body)
			await get_tree().create_timer(float(wait_sec)).timeout
			_send_request()
		else:
			request_failed.emit("서버가 너무 바빠요. 잠시 후 다시 말을 걸어주세요.")
		return

	push_error("CloudBackend: HTTP %d — %s" % [response_code, body.get_string_from_utf8()])
	request_failed.emit("오류가 발생했어요 (HTTP %d). 잠시 후 다시 시도해주세요." % response_code)

## 429 응답 본문에서 retry_after_seconds 값을 파싱한다
func _parse_retry_after(body: PackedByteArray) -> int:
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		return 22
	var data: Dictionary = json.get_data()
	return data.get("error", {}).get("metadata", {}).get("retry_after_seconds", 22)

## api_keys.cfg → 환경 변수 → @export 순서로 키를 탐색한다
func _resolve_api_key() -> String:
	if FileAccess.file_exists(_KEY_FILE):
		var file := FileAccess.open(_KEY_FILE, FileAccess.READ)
		if file:
			var key := file.get_as_text().strip_edges()
			file.close()
			if key != "" and not key.begins_with("여기에"):
				return key

	var env_key := OS.get_environment("OPENROUTER_API_KEY")
	if env_key != "":
		return env_key

	return api_key
