# CharacterMind for Godot

**Godot 4용 AI NPC 프레임워크** — 로컬 GGUF 모델로 인터넷 없이 완전 오프라인 구동

> 2026 오픈소스 개발자대회 출품작 | 학생 부문 · 자유과제 · 인공지능

<div align="center">

![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=for-the-badge)
![Godot](https://img.shields.io/badge/Godot-4.4+-blue?style=for-the-badge&logo=godot-engine&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-478CBF?style=for-the-badge&logo=godot-engine&logoColor=white)
![LLM](https://img.shields.io/badge/LLM-llama.cpp-green?style=for-the-badge)

</div>

<br>

---

## 🎬 시연 영상

<div align="center">

[![시연 영상](https://img.youtube.com/vi/IXyk5Yk5PlI/maxresdefault.jpg)](https://youtu.be/IXyk5Yk5PlI)

</div>

---

## 📋 목차

- [시연 영상](#-시연-영상)
- [프로젝트 소개](#-프로젝트-소개)
- [주요 기능](#-주요-기능)
- [스크린샷](#-스크린샷)
- [시스템 아키텍처](#-시스템-아키텍처)
- [사용 방법](#-사용-방법)
  - [시스템 요구사항](#시스템-요구사항)
  - [필수 프로그램 설치](#필수-프로그램-설치)
- [라이선스 및 기여](#-라이선스-및-기여)

---

## 🚀 프로젝트 소개

Convai, Inworld AI 등 Unity나 Unreal Engine에서 사용할 수 있는 장기 기억·감정·가드레일을 갖춘 AI NPC 툴체인이 자리 잡기 시작했지만, 인디 개발 산업에서 주목받는 Godot 생태계에는 이에 대응하는 도구가 없습니다. 로컬 LLM 추론 애드온인 [NobodyWho](https://github.com/nobodywho-ooo/nobodywho)가 등장했지만, 이는 모델을 실행하는 추론 엔진일 뿐 그 위에서 캐릭터를 실질적으로 구성하는 기억 관리·감정 전이·안전장치·게임 로직 연동 등은 여전히 개발자가 HTTPRequest를 통한 API 직접 호출 등의 임시방편으로 남아 있습니다. 이로 인해 매번 백지 상태에서 처음부터 구현해야 하는 공백이 있습니다. 

**CharacterMind for Godot**은 이 공백을 채우기 위한 Godot 4용 오픈소스 캐릭터 프레임워크입니다. NobodyWho를 추론 백엔드로 사용하며, 장기 기억 ·감정 상태·가드레일·액션 매핑을 담당하는 Node를 Scene에 배치하는 것만으로도 쉽게 AI NPC를 구축할 수 있습니다. 비동기 처리나 프롬프트 설계를 처음부터 구현할 필요 없이, `addons/character_mind/` 폴더를 프로젝트에 배치하고 Inspector에서 캐릭터 설정을 채우는 것으로 구현이 가능합니다. 인디 게임 산업이나 개인 개발자가 큰 자본 없이도 오픈소스를 통해 쉽게 AI NPC를 구현할 수 있는 프레임워크입니다.

---

## ✨ 주요 기능

- **완전 오프라인 구동** — 인터넷 연결 없이 로컬 GGUF 모델만으로 NPC 대화 생성
- **모듈형 노드 설계** — 필요한 기능만 씬에 추가, 불필요한 노드는 생략 가능
- **감정 시스템** — 호감도·신뢰도·감정 상태가 대화 흐름에 따라 실시간으로 변화
- **장기 기억** — 임베딩 기반 의미론적 검색으로 과거 대화 내용을 맥락에 따라 회상
- **가드레일** — 캐릭터 설정에 맞지 않는 발언을 차단하고 자연스러운 fallback 대사로 대체
- **액션 시스템** — 특정 대화 조건에서 게임 이벤트를 트리거
- **세이브·로드** — 캐릭터 감정 상태와 기억을 자동으로 저장하고 복원
- **클라우드 백엔드** — 로컬 환경이 부족할 경우 OpenRouter API로 즉시 전환 가능

### 노드 구성

| 노드 | 역할 |
|---|---|
| `CharacterChat` | 대화 진입점. 다른 모든 노드를 조율하며 `send_message()` / `switch_character()` 제공 |
| `CharacterGuardrail` | 입력·출력 콘텐츠 필터링. 부적절한 발언을 fallback 대사로 대체 |
| `CharacterEmotion` | 호감도·신뢰도 추적 및 관계 단계(Stage) 관리 |
| `CharacterMood` | 대화 중 단기 감정 상태 (기쁨·분노·슬픔 등) |
| `CharacterMemory` | 임베딩 기반 장기 기억 저장·검색 |
| `CharacterAction` | 대화 내 특정 조건에서 게임 이벤트를 트리거 |
| `CharacterPerception` | 시간·장소·최근 이벤트 컨텍스트를 프롬프트에 주입 |
| `CharacterLore` | 세계관 또는 캐릭터 전용 지식을 관련도 기반으로 주입 |
| `CharacterDialogueState` | 턴 관리. 응답 생성 중 중복 요청을 방지 |
| `CharacterSaveManager` | 감정 상태와 기억을 자동 세이브·로드 |

---

## 📸 스크린샷

**동일한 입력, 다른 페르소나**

<div align="center">
  <img width="48%" src="https://github.com/user-attachments/assets/ae2be978-9de6-4850-a25c-e5bbd7b42d46" alt="앨리스 대화 데모">
  <img width="48%" src="https://github.com/user-attachments/assets/d23f01d1-8010-409d-9e0c-e014de8e9aa8" alt="밥 대화 데모">
</div>

 — 같은 사용자 프롬프트에도 캐릭터 설정에 따라 말투와 반응이 달라집니다.

<br>

**Godot 에디터 설정 화면**

<div align="center"><img width="700" src="https://github.com/user-attachments/assets/74554563-a37e-4106-8ad3-1a1ed6b6ff8c" alt="Godot 씬 트리와 CharacterProfile Inspector"></div>

① 씬 노드 트리에서 필요한 노드를 골라 배치합니다.
② Inspector에서 캐릭터 이름·성격·말투 등 페르소나를 직접 입력합니다.

---

## 🏗️ 시스템 아키텍처

```
addons/character_mind/
├── chat/           # 대화 조율 (핵심)
├── backend/        # 추론 백엔드 (로컬 / 클라우드)
├── config/         # 캐릭터 설정
├── emotion/        # 호감도·신뢰도·감정 상태
├── memory/         # 장기 기억
├── guardrail/      # 콘텐츠 필터
├── action/         # 이벤트 트리거
├── perception/     # 상황 인식
├── lore/           # 세계관·지식 주입
├── save/           # 세이브·로드
├── dialogue/       # 턴 관리
└── examples/       # 예시 씬 및 프로필
```

`CharacterChat`이 중심에서 모든 노드를 조율합니다. 플레이어 메시지는 가드레일 검사 → 컨텍스트 빌드 → 백엔드 추론 → 응답 후처리 순으로 처리된 후 게임 엔진으로 전달됩니다.

---

## 🛠️ 사용 방법

### 시스템 요구사항

| 항목 | 버전 / 비고 |
|---|---|
| Godot | 4.4 이상 |
| NobodyWho | AssetLib에서 설치 (`nobodywho` 검색) |
| 추론 모델 | GGUF 포맷 — 아래 권장 모델 참고 |
| 임베딩 모델 | nomic-embed-text GGUF — `CharacterMemory` 사용 시 필수 |

### 필수 프로그램 설치

#### 1단계. 플러그인 설치

> NobodyWho를 먼저 설치해야 character_mind 플러그인이 오류 없이 활성화됩니다.

1. 이 저장소를 클론하거나 ZIP으로 다운로드
2. `addons/character_mind/` 폴더를 자신의 Godot 프로젝트에 복사
3. Godot AssetLib에서 **NobodyWho** 설치 (AssetLib → `nobodywho` 검색)
4. `프로젝트 > 프로젝트 설정 > 플러그인`에서 **character_mind** 활성화

#### 2단계. 모델 준비

프로젝트 루트에 `models/` 폴더를 만들고 GGUF 모델 파일을 배치합니다.

```
models/
├── your-model-Q4_K_M.gguf              # 추론 모델
└── nomic-embed-text-v1.5.Q8_0.gguf    # 임베딩 모델 (장기 기억 사용 시)
```

| 용도 | 권장 | 비고 |
|---|---|---|
| 추론 | 7B 이상 GGUF 모델 | [Hugging Face](https://huggingface.co/models?search=gguf)에서 검색 |
| 임베딩 | [nomic-embed-text-v1.5](https://huggingface.co/nomic-ai/nomic-embed-text-v1.5-GGUF) | 장기 기억 기능에 필수 |

> 개발·테스트는 Qwen2.5-1.5B-Instruct Q3_K_M GGUF로 진행했으나 응답 품질이 낮습니다. GPU 환경이라면 7B 이상을 권장합니다.

모델 파일을 배치한 후, 씬의 `LocalBackend` 노드를 선택하고 Inspector에서 모델 경로를 지정합니다.

#### 3단계. 캐릭터 프로필 만들기

`File > New Resource > CharacterProfile`에서 새 `.tres` 파일을 생성하고 Inspector에서 이름·성격·말투 등을 채웁니다.

예시 프로필: `addons/character_mind/examples/characters/`

#### 4단계. 씬에 노드 추가

```
CharacterChat              ← 필수: 대화 진입점
├── LocalBackend           ← 로컬 LLM 백엔드
├── CharacterGuardrail     ← 콘텐츠 필터
├── CharacterEmotion       ← 호감도·신뢰도 추적
├── CharacterMood          ← 단기 감정 상태
├── CharacterMemory        ← 장기 기억
│   └── EmbeddingModel     ← NobodyWho 임베딩 노드
├── CharacterAction        ← 게임 이벤트 트리거
├── CharacterPerception    ← 시간·장소 컨텍스트 주입
├── CharacterLore          ← 세계관·지식 주입
├── CharacterDialogueState ← 턴 관리
└── CharacterSaveManager   ← 세이브·로드
```

`CharacterChat`은 연결된 노드만 참조하므로 필요하지 않은 노드는 생략할 수 있습니다.

#### 5단계. 코드 연결

```gdscript
@onready var npc_chat: CharacterChat = $CharacterChat

func _ready() -> void:
    npc_chat.response_received.connect(_on_response)

func _on_send_pressed() -> void:
    npc_chat.send_message(input_box.text)

func _on_response(text: String) -> void:
    chat_log.append_text(text)
```

동작하는 전체 예시는 `addons/character_mind/examples/`를 참고하세요.

**캐릭터 전환**

하나의 `CharacterChat` 노드로 여러 캐릭터를 전환할 수 있습니다.

```gdscript
@export var profile_alice: CharacterProfile
@export var profile_bob: CharacterProfile

func _on_switch_pressed() -> void:
    npc_chat.switch_character(profile_bob)
```

`switch_character()`를 호출하면 감정 상태와 기억이 새 캐릭터의 상태로 교체됩니다.
이전 캐릭터의 상태는 `CharacterSaveManager`가 활성화된 경우 자동으로 저장됩니다.

**시그널 레퍼런스**

| 시그널 | 인자 | 발생 시점 |
|---|---|---|
| `response_received` | `text: String` | 응답이 완전히 끝났을 때 최종 텍스트와 함께 |
| `response_token` | `text: String` | 토큰이 생성될 때마다 호출 (스트리밍·타이핑 효과용) |
| `guardrail_blocked` | `fallback: String` | 가드레일이 작동해 응답이 차단됐을 때 |
| `request_failed` | `message: String` | 백엔드 오류로 응답을 받지 못했을 때 |

#### 주요 설정

대부분의 설정은 `CharacterAIConfig` 리소스를 Inspector에서 열어 편집합니다.

**금지 키워드 설정**

`blocked_categories`에 카테고리명과 키워드 목록을 딕셔너리로 입력합니다. 해당 키워드가 입력 또는 출력에 포함되면 NPC 응답이 차단되고 fallback 대사로 대체됩니다.

```gdscript
npc_chat.config.blocked_categories["욕설"] = ["keyword1", "keyword2"]
```

**화제 전환 주제 설정**

차단 대신 자연스럽게 화제를 돌리게 하려면 `forbidden_topics`를 사용합니다.

```gdscript
npc_chat.config.forbidden_topics = ["정치", "종교"]
```

**fallback 대사 설정**

가드레일이 작동했을 때 NPC가 말할 대사입니다. 캐릭터별로 다른 대사를 쓰려면 `CharacterProfile`의 `guardrail_fallbacks`를 사용합니다.

```gdscript
# 공통 fallback (CharacterAIConfig)
npc_chat.config.guardrail_fallback_lines = ["그건 잘 모르겠는데요.", "다른 이야기를 해 볼까요?"]

# 캐릭터별 fallback → CharacterProfile .tres 파일에서 guardrail_fallbacks 항목 편집
```

**기억 용량 조정**

```gdscript
npc_chat.config.max_memory_entries = 30       # 최대 기억 항목 수 (기본값: 20)
npc_chat.config.memory_entries_per_prompt = 5 # 턴당 주입할 기억 수 (기본값: 3)
```

**응답 스타일 조정**

```gdscript
npc_chat.config.temperature = 0.8  # 높을수록 창의적, 낮을수록 일관된 답변 (기본값: 0.6)
npc_chat.config.system_prompt = "너는 게임 속 NPC야. 답변은 2~3문장으로 짧게 유지해."
```

#### 클라우드 백엔드 사용 (선택)

로컬 GPU 환경이 없을 경우 `LocalBackend` 대신 `CloudBackend`를 사용할 수 있습니다.

1. [OpenRouter](https://openrouter.ai/)에서 API 키 발급
2. `api_keys.cfg.example`을 복사해 `api_keys.cfg`로 저장 후 API 키 입력
3. 씬의 백엔드 노드를 `LocalBackend` → `CloudBackend`로 교체

> `api_keys.cfg`는 `.gitignore`에 포함되어 있으므로 실수로 커밋되지 않습니다.

---

## 📄 라이선스 및 기여

이 프로젝트는 [MIT License](LICENSE) 하에 배포됩니다.

버그 제보나 개선 제안은 [Issues](../../issues)를 통해 남겨주세요.

### 참고 및 크레딧

- [NobodyWho](https://github.com/nobodywho-ooo/nobodywho) — Godot용 로컬 LLM 런타임 (llama.cpp 기반), EUPL-1.2
- [Godot Engine](https://godotengine.org/) — 오픈소스 게임 엔진, MIT License
- 이 프로젝트의 일부 코드는 [Claude (Anthropic)](https://claude.ai)의 도움을 받아 작성되었습니다
