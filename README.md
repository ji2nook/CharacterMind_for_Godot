# CharacterMind for Godot

**Godot 4용 AI NPC 프레임워크** — 로컬 GGUF 백엔드 모델 사용 시 완전 오프라인 구동

> 2026 오픈소스 개발자대회 출품작 | 학생 부문 · 자유과제 · 인공지능

<div align="center">

![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=for-the-badge)
![Godot](https://img.shields.io/badge/Godot-4.7+-blue?style=for-the-badge&logo=godot-engine&logoColor=white)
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
- [트러블슈팅](#-트러블슈팅)
- [사용 방법](#-사용-방법)
  - [시스템 요구사항](#시스템-요구사항)
  - [필수 프로그램 설치](#필수-프로그램-설치)
- [관련 프로젝트](#-관련-프로젝트)
- [라이선스 및 기여](#-라이선스-및-기여)

---

## 🚀 프로젝트 소개

Convai, Inworld AI 등 Unity나 Unreal Engine에서 사용할 수 있는 장기 기억·감정·가드레일을 갖춘 AI NPC 툴체인이 자리 잡기 시작했지만, 인디 개발 산업에서 주목받는 Godot 생태계에는 이에 대응하는 도구가 없습니다. 로컬 LLM 추론 애드온인 [NobodyWho](https://github.com/nobodywho-ooo/nobodywho)가 등장했지만, 이는 모델을 실행하는 추론 엔진일 뿐 그 위에서 캐릭터를 실질적으로 구성하는 기억 관리·감정 전이·안전장치·게임 로직 연동 등은 여전히 개발자가 HTTPRequest를 통한 API 직접 호출 등의 임시방편으로 남아 있습니다. 이로 인해 매번 백지 상태에서 처음부터 구현해야 하는 공백이 있습니다. 

**CharacterMind for Godot**은 이 공백을 채우기 위한 Godot 4용 오픈소스 캐릭터 프레임워크입니다. NobodyWho를 추론 백엔드로 사용하며, 장기 기억 ·감정 상태·가드레일·액션 매핑을 담당하는 Node를 Scene에 배치하는 것만으로도 쉽게 AI NPC를 구축할 수 있습니다. 비동기 처리나 프롬프트 설계를 처음부터 구현할 필요 없이, `addons/character_mind/` 폴더를 프로젝트에 배치하고 Inspector에서 캐릭터 설정을 채우는 것으로 구현이 가능합니다. 인디 게임 산업이나 개인 개발자가 큰 자본 없이도 오픈소스를 통해 쉽게 AI NPC를 구현할 수 있는 프레임워크입니다.

### 프로젝트 정보

- **구분**: 2026 오픈소스 개발자대회 학생 부문 - 자유과제 출품작 / 개인 프로젝트
- **기간**: 2026.07.28. ~ 2026.08.25.

---

## ✨ 주요 기능

- **완전 오프라인 구동** — 인터넷 연결 없이 로컬 GGUF 모델만으로 NPC 대화 생성
- **모듈형 노드 설계** — 필요한 기능만 씬에 추가, 불필요한 노드는 생략 가능
- **감정 시스템** — 호감도·신뢰도·감정 상태가 대화 흐름에 따라 실시간으로 변화
- **장기 기억** — 임베딩 모델 연결 시 의미 기반 검색, 미연결 시 키워드/최신성 기반 검색으로 과거 대화를 회상
- **가드레일** — 키워드 필터 + 시스템 프롬프트로 금지 주제에 대한 화제 전환
- **액션 시스템** — 특정 대화 조건에서 게임 이벤트를 트리거
- **세이브·로드** — 캐릭터 감정 상태와 기억을 자동으로 저장하고 복원
- **클라우드 백엔드** — 로컬 환경이 부족할 경우 OpenRouter API로 즉시 전환 가능

### 노드 구성

| 노드 | 역할 |
|---|---|
| `CharacterChat` | 대화 진입점. 다른 모든 노드를 조율하며 `send_message()` / `switch_character()` 제공 |
| `LocalBackend` | NobodyWho 기반 로컬 추론 백엔드. `NobodyWhoModel` 노드를 연결해 인터넷 없이 동작 |
| `CloudBackend` | OpenRouter(OpenAI 호환) API 백엔드. 업스트림 오류 시 최대 3회 재시도, `frequency_penalty`로 반복 응답 억제 |
| `CharacterGuardrail` | 입력·출력 콘텐츠 필터링. 부적절한 발언을 fallback 대사로 대체 |
| `CharacterEmotion` | 호감도·신뢰도 추적 및 관계 단계(Stage) 관리 |
| `CharacterMood` | 대화 중 단기 감정 상태 (기쁨·분노·슬픔 등) |
| `CharacterMemory` | 장기 기억 저장·검색 (임베딩 유사도 검색, 임베딩 미연결 시 키워드 검색으로 대체) |
| `CharacterAction` | 대화 내 특정 조건에서 게임 이벤트를 트리거 |
| `CharacterPerception` | 시간·장소·최근 이벤트 컨텍스트를 프롬프트에 주입 |
| `CharacterLore` | 세계관 또는 캐릭터 전용 지식을 관련도 기반으로 주입 |
| `CharacterDialogueState` | 턴 관리. 응답 생성 중 중복 요청을 방지 |
| `CharacterSaveManager` | 감정 상태와 기억을 자동 세이브·로드 |
| `WorldSaveManager` | 캐릭터 간 공유 플래그(이벤트 완료 여부 등) 저장. `CharacterChat`과 독립적으로 게임 코드에서 직접 호출 |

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

## 🔧 트러블슈팅

<details>
<summary><b>1. 소형 모델의 반복 루프 응답</b></summary>

**문제**
테스트용 소형 모델(Qwen2.5-1.5B Q3_K_M)이 같은 문장을 끝없이 반복하는 응답을 생성하고, 그 응답이 대화 기록에 남아 다음 턴도 계속 오염되었습니다.

**원인**
저용량 양자화 모델의 반복 생성 경향 + 반복된 응답이 히스토리에 누적되며 같은 패턴을 강화

**해결**
반복된 응답을 자동으로 탐지하여 제거하도록 하였습니다 ([ab9b371](https://github.com/ji2nook/CharacterMind_for_Godot/commit/ab9b371)).

- 응답 앞 30자가 100자 이상 응답 안에서 5회 이상 등장하면 반복 루프로 판정
- 판정된 응답은 버리고 대화 기록을 초기화하여 오염 전파 차단
- 클라우드 백엔드에는 `frequency_penalty`(0.8) 적용으로 재발 억제

**결과**
루프 발생 시 대화가 오염되지 않고 즉시 재시도 가능한 상태로 복구됩니다.
</details>

<details>
<summary><b>2. 실시간 스트리밍과 출력 가드레일 간 충돌</b></summary>

**문제**
초기에는 토큰 단위 스트리밍으로 응답을 출력했으나, 출력 가드레일을 적용하자 금지 키워드가 검사 전에 이미 화면에 노출되는 문제가 발생했습니다.

**원인**
키워드는 응답 어디에서나 등장할 수 있기 때문에, 응답이 끝나기 전에는 안전 여부를 확정할 수 없었습니다.

**해결**
[18befb1](https://github.com/ji2nook/CharacterMind_for_Godot/commit/18befb1)

- 토큰 스트리밍을 제거하고, 응답 완료 후 전체 텍스트를 가드레일로 검사한 뒤 통과한 경우에만 전달
- 체감 지연을 줄이기 위해 예시 씬에서 통과한 응답을 단어 단위로 나눠 타이핑 효과로 표시

**결과**
부적절한 출력이 화면에 잠깐이라도 노출되는 경우를 원천 차단하였습니다. 첫 문자 출력까지의 지연이 늘어나는 트레이드오프를 선택하였습니다.
</details>

<details>
<summary><b>3. 첫 대화에서도 NPC가 플레이어를 이미 아는 사람처럼 대하는 문제</b></summary>

**문제**
처음 말을 건 NPC가 이미 플레이어를 알고 인물로 인식하여 반응하는 문제가 발생했습니다.

**원인**
프롬프트에 호감도, 신뢰도 수치만 주입하고, 플레이어와 처음 만났다는 정보가 없어서 모델이 관계를 임의로 가정했습니다.

**해결**
[2599647](https://github.com/ji2nook/CharacterMind_for_Godot/commit/2599647)

- `CharacterEmotion`에 `_has_met` 플래그를 추가하고, 첫 대화일 때 "지금이 처음 만나는 것"이라는 상황을 프롬프트에 주입
- 이 플래그를 세이브 데이터에 포함하여 재시작 후에도 유지

**결과**
첫 대화에서 초면인 상대에 맞는 반응을 보이고, 두 번째 만남부터는 기존 관계를 이어갑니다.
</details>

<details>
<summary><b>4. 최대 기억 초과 이후 새 대화를 기억하지 못하는 문제</b></summary>

**문제**
기억이 최대 개수인 20개에 도달한 뒤부터 새로 추가된 기억이 다음 턴에 곧바로 삭제되는 문제가 있었습니다. NPC가 처음 19개의 대화만 기억하고 이후 대화는 기억하지 못했습니다.

**원인**
용량을 초과하면 importance 기준으로 정렬한 뒤 맨 앞 항목을 제거하는 방식이었지만, 기본 importance가 모두 1로 같아 정렬 후 순서에 의미가 없었습니다. Godot의 `sort_custom`은 기준값이 같은 항목끼리의 원래 순서를 유지하지 않는 불안정 정렬이기 때문입니다.

**해결**
importance가 같으면 추가 순서(`turn`)가 작은 항목이 앞에 오도록 정렬 기준을 2단계로 지정 ([f937177](https://github.com/ji2nook/CharacterMind_for_Godot/commit/f937177))

**결과**
가장 오래된 기억부터 순차적으로 제거되는 방식이 적용되었습니다.
</details>

<details>
<summary><b>5. 연달아 저장된 기억에 같은 임베딩이 저장되는 문제</b></summary>

**문제**
한 턴이 끝나면 플레이어 대사와 NPC 대사가 연달아 기억에 저장되는데, NPC 대사 항목에 플레이어 대사의 임베딩이 저장되었습니다. 이로 인해 의미 기반 검색에서 의도하지 않은 기억을 가져올 수 있는 문제가 발생했습니다.

**원인**
`add_entry()`가 호출될 때마다 인코더의 `encoding_finished` 시그널에 일회성 콜백을 연결했습니다. 요청 두 개가 연달아 들어오면 첫 번째 결과가 도착하는 순간 두 콜백이 모두 실행되어 같은 임베딩을 받고, 두 번째 결과는 받을 곳이 없어 폐기되거나 다음 질문의 인코딩 결과와 섞일 수 있었습니다.

**해결**
([4d351be](https://github.com/ji2nook/CharacterMind_for_Godot/commit/4d351be))

- 인코딩 요청을 큐에 넣고 하나씩 순서대로 처리
- 플레이어 질문의 인코딩도 같은 직렬화 경로(`encode_text()`)를 거치도록 통일

**결과**
연달아 저장된 각 기억이 각각 임베딩을 가지도록 수정되었습니다.
</details>

---

## 🛠️ 사용 방법

### 시스템 요구사항

| 항목 | 버전 / 비고 |
|---|---|
| Godot | 4.7 이상 |
| NobodyWho | AssetLib에서 설치 (`nobodywho` 검색) |
| 추론 모델 | GGUF 포맷 — 아래 권장 모델 참고 |
| 임베딩 모델 | nomic-embed-text GGUF — 선택 (미설치 시 기억 검색이 키워드 방식으로 동작) |

### 필수 프로그램 설치

#### 1단계. 플러그인 설치

> `LocalBackend`가 NobodyWho 타입을 참조하기 때문에, 클라우드 백엔드만 사용하더라도 NobodyWho를 먼저 설치해야 스크립트 오류가 발생하지 않습니다.

1. Godot AssetLib에서 **NobodyWho** 설치 (AssetLib → `nobodywho` 검색)
2. [Releases](https://github.com/ji2nook/CharacterMind_for_Godot/releases/latest)에서 최신 zip 다운로드
3. `addons/character_mind/` 폴더를 자신의 Godot 프로젝트의 `addons/`에 복사
4. 에디터를 재시작하면 노드 추가 창(`Ctrl+A`)에서 `CharacterChat` 등을 검색해 바로 추가할 수 있습니다 (모든 노드가 `class_name`으로 등록되어 있어 별도 플러그인 활성화가 필요 없습니다)

#### 2단계. 모델 준비

프로젝트 루트에 `models/` 폴더를 만들고 GGUF 모델 파일을 배치합니다.

```
models/
├── your-model-Q4_K_M.gguf              # 추론 모델
└── nomic-embed-text-v1.5.Q8_0.gguf     # 임베딩 모델 (선택: 의미 기반 기억 검색용)
```

| 용도 | 권장 | 비고 |
|---|---|---|
| 추론 | 7B 이상 GGUF 모델 | [Hugging Face](https://huggingface.co/models?search=gguf)에서 검색 |
| 임베딩 | [nomic-embed-text-v1.5](https://huggingface.co/nomic-ai/nomic-embed-text-v1.5-GGUF) |  선택 (의미 기반 기억 검색 시 권장) |

> 개발·테스트는 Qwen2.5-1.5B-Instruct Q3_K_M GGUF로 진행했으나 응답 품질이 낮습니다. GPU 환경이라면 7B 이상을 권장합니다.

모델 파일은 NobodyWho 노드를 통해 연결합니다.


1. 씬에 `NobodyWhoModel` 노드를 추가하고, Inspector의 `Model Path`에 추론 모델(`res://models/your-model-Q4_K_M.gguf`)을 지정
2. `LocalBackend`의 `Model Node`에 1번 노드를 지정
3. (선택) 임베딩 기반 기억 검색을 사용하려면
    - `NobodyWhoModel`을 하나 더 추가하여 `Model Path`에 임베딩 모델을 지정
    - `NobodyWhoEncoder` 노드를 추가하고 `Model Node`에 위 노드를 지정
    - `CharacterMemory`의 `Embedding Node`에 `NobodyWhoEncoder`를 지정

#### 3단계. 캐릭터 프로필 만들기

`File > New Resource > CharacterProfile`에서 새 `.tres` 파일을 생성하고 Inspector에서 이름·성격·말투 등을 채웁니다.

예시 프로필: `addons/character_mind/examples/characters/`

#### 4단계. 씬에 노드 추가

```
SharedModel (NobodyWhoModel)          ← 추론 모델 (LocalBackend 사용 시)
LocalBackend 또는 CloudBackend        ← 추론 백엔드 (필수, 둘 중 하나)
CharacterChat                         ← 필수: 대화 진입점
├── CharacterGuardrail                ← 콘텐츠 필터
├── CharacterEmotion                  ← 호감도·신뢰도 추적
├── CharacterMood                     ← 단기 감정 상태
├── CharacterMemory                   ← 장기 기억
├── CharacterAction                   ← 게임 이벤트 트리거
├── CharacterPerception               ← 시간·장소 컨텍스트 주입
├── CharacterDialogueState            ← 턴 관리
├── CharacterSaveManager              ← 세이브·로드
├── EncoderModel (NobodyWhoModel)     ← (선택) 임베딩 모델
└── EmbeddingModel (NobodyWhoEncoder) ← (선택) 기억 임베딩 생성
```

노드를 배치한 뒤 `CharacterChat`을 선택하고, Inspector의 각 슬롯(`Backend`, `Guardrail`, `Emotion`, `Memory` 등)에 해당 노드를 끌어다 지정합니다. `Backend`와 `Config`는 필수이며, 나머지 슬롯은 비워두면 해당 기능 없이 동작합니다. `CharacterSaveManager`도 자신의 `Emotion`, `Mood`, `Memory` 슬롯을 같은 방식으로 지정해야 합니다.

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
| `response_token` | `text: String` | 가드레일을 통과한 응답이 준비됐을 때 한 번 발생 (차단 시에는 발생하지 않음). 예시 씬은 이 텍스트를 단어 단위로 나눠 타이핑 효과로 표시 |
| `guardrail_blocked` | `fallback: String` | 가드레일이 작동해 응답이 차단됐을 때 |
| `request_failed` | `message: String` | 백엔드 오류로 응답을 받지 못했을 때 |

> 출력 가드레일이 전체 응답을 검사한 뒤 내보내기 때문에 토큰 단위 실시간 스트리밍은 지원하지 않습니다.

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

**세계 공유 상태 저장 (WorldSaveManager)**

여러 캐릭터가 함께 참조하는 이벤트 플래그를 저장합니다. 종료 시 자동 저장되며, 불러오기는 직접 호출해야 합니다.

```gdscript
@onready var world_save: WorldSaveManager = $WorldSaveManager

func _ready() -> void:
    world_save.load()

func _on_festival_finished() -> void:
    world_save.set_flag("festival_complete", true)

func _can_enter_castle() -> bool:
    return world_save.get_flag("festival_complete", false)
```

#### 클라우드 백엔드 사용 (선택)

로컬 GPU 환경이 없을 경우 `LocalBackend` 대신 `CloudBackend`를 사용할 수 있습니다. 현재 예시 씬은 기본적으로 `CloudBackend`에 연결되어 있습니다. 오프라인으로 실행하려면 `NPCChat`의 `Backend` 슬롯을 `LocalBackend`로 바꾸고, `SharedModel`의 `Model Path`에 보유한 GGUF 모델을 지정해야 합니다.

1. [OpenRouter](https://openrouter.ai/)에서 API 키 발급
2. 아래 방법 중 하나로 키 설정 (위에서부터 우선 적용)
   - `api_keys.cfg.example`을 복사해 프로젝트 루트에 `api_keys.cfg`로 저장하고, 내용을 키 한 줄로 교체
   - 환경 변수 `OPENROUTER_API_KEY`
   - `CloudBackend` Inspector의 `Api Key` 직접 입력 (테스트용, 커밋 전 반드시 비울 것)
3. `CharacterChat`의 `Backend` 슬롯을 `CloudBackend`로 지정
4. 사용할 모델은 `CloudBackend`의 `Model`에서 변경 (기본값: `nvidia/nemotron-3-ultra-550b-a55b:free`)

> ⚠️ **API 키 보안 안내**
> - `api_keys.cfg`는 `.gitignore`에 포함되어 있어 실수로 커밋되지 않습니다.
> - 이 방식은 **에디터에서 개발·테스트할 때를 위한 것**입니다. `.cfg`는 Godot 리소스가 아니므로 게임을 내보내면(export) 기본적으로 포함되지 않으며, export 필터에 추가해 포함시키면 플레이어가 키를 꺼내 볼 수 있습니다.
> - Inspector의 `Api Key`에 입력한 값은 씬 파일(`.tscn`)에 저장되어 배포물에 그대로 포함됩니다.
> - 실제 배포 시에는 클라이언트에 키를 두지 말고, 자체 서버를 거쳐 OpenRouter를 호출하는 구조를 권장합니다.

---

## 🔗 관련 프로젝트

- [Adaptive Streaming LLM-TTS for Games](https://github.com/ji2nook/Adaptive_Streaming_LLM_TTS_for_Games): AI NPC의 음성 응답 지연을 줄이기 위한 LLM-TTS 적응형 스트리밍 파이프라인 (졸업논문). AI NPC의 응답 생성 이후 음성 출력까지의 단계를 다룹니다.

---

## 📄 라이선스 및 기여

이 프로젝트는 [MIT License](LICENSE) 하에 배포됩니다.

버그 제보나 개선 제안은 [Issues](../../issues)를 통해 남겨주세요.

### 참고 및 크레딧

- [NobodyWho](https://github.com/nobodywho-ooo/nobodywho) — Godot용 로컬 LLM 런타임 (llama.cpp 기반), EUPL-1.2
- [Godot Engine](https://godotengine.org/) — 오픈소스 게임 엔진, MIT License
- 이 프로젝트의 일부 코드는 [Claude (Anthropic)](https://claude.ai)의 도움을 받아 작성되었습니다
