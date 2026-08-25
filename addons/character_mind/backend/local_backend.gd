extends CharacterBackend
class_name LocalBackend

## NobodyWho(llama.cpp) 기반 로컬 추론 백엔드

## 추론을 실행할 NobodyWhoModel 노드
@export var model_node: NobodyWhoModel
## NobodyWhoChat에 할당할 최대 컨텍스트 토큰 수 — 클수록 VRAM 사용량이 늘어난다
@export var context_length: int = 4096

var _chat: NobodyWhoChat
var _worker_started: bool = false

func _ready() -> void:
	_setup_chat()

## 메시지를 로컬 모델에 전달한다 — 로컬 백엔드는 히스토리를 NobodyWhoChat이 관리하므로 raw_message를 사용하지 않는다
func say(message: String, _raw_message: String = "") -> void:
	# 실제로 사용될 때 처음 한 번만 워커를 시작 — 다른 백엔드 사용 시 모델 로드를 막는다
	if not _worker_started:
		_worker_started = true
		_chat.start_worker()
	if _chat.system_prompt != system_prompt:
		_chat.system_prompt = system_prompt
	_chat.ask(message)

## 대화 기록을 초기화하고 NobodyWhoChat을 새로 생성한다
func reset() -> void:
	_worker_started = false
	_setup_chat()

func get_model_name() -> String:
	if not model_node:
		return ""
	return model_node.model_path.get_file().get_basename()

func _setup_chat() -> void:
	if _chat:
		_chat.response_finished.disconnect(_on_finished)
		_chat.worker_failed.disconnect(_on_worker_failed)
		remove_child(_chat)
		_chat.free()
	_chat = NobodyWhoChat.new()
	add_child(_chat)
	# GDExtension은 _ready() 이후에 프로퍼티를 설정해야 안전하다
	_chat.model_node = model_node
	_chat.context_length = context_length
	_chat.system_prompt = system_prompt
	_chat.response_finished.connect(_on_finished)
	_chat.worker_failed.connect(_on_worker_failed)

func _on_finished(text: String) -> void:
	response_finished.emit(text)

func _on_worker_failed(error: String) -> void:
	push_error("LocalBackend: 오류 — %s" % error)
	if "context" in error.to_lower() and ("shift" in error.to_lower() or "larger" in error.to_lower()):
		request_failed.emit("시스템 프롬프트가 너무 길어요. context_length를 늘리거나 시스템 프롬프트를 줄여주세요.")
	elif "memory" in error.to_lower() or "null reference" in error.to_lower():
		request_failed.emit("메모리가 부족해요. 다른 앱을 닫거나 context_length를 줄여보세요.")
	else:
		request_failed.emit("오류가 발생했어요. 에디터 출력 창에서 자세한 내용을 확인하세요.")
