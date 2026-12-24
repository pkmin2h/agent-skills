# agent-skills

Codex와 Claude Code의 개인 전역 스킬을 관리하는 저장소입니다. 공통 지침은 스킬별 `core.md`에 두고 플랫폼별 래퍼를 개인 스킬 경로에 연결합니다.

## 빠른 시작

저장소를 `~/PROJECT/agent-skills`에 clone한 뒤 해당 디렉터리에서 실행합니다.

```bash
./install.sh
```

다시 실행하면 새 스킬을 연결하고, 이 저장소에서 삭제되거나 이름이 바뀐 스킬의 기존 링크를 제거합니다. 기존 설정과 다른 파일 및 링크는 보존합니다. 충돌이 보고되면 해당 경로를 직접 확인하고 정리한 후 다시 실행하세요. 스크립트는 clone이나 pull을 실행하지 않습니다.

플랫폼 폴더가 삭제되면 해당 링크를 제거합니다. 폴더가 남아 있으면 `SKILL.md`가 잠시 없어도 링크를 유지하고 구성 오류를 보고합니다. 설치 전에 비어 있지 않은 `core.md`와 `SKILL.md`를 확인합니다.

### 저장소를 이동한 경우

기존 링크는 이전 checkout 경로를 가리킵니다. `readlink ~/.agents/skills/<name>` 또는 `readlink ~/.claude/skills/<name>`으로 대상을 확인하세요. 이전 checkout을 가리키는 심볼릭 링크만 해당 링크 경로에서 제거한 뒤 새 위치에서 `./install.sh`를 실행합니다. 실제 스킬 디렉터리는 삭제하지 마세요.

## 구조

```text
skills/<name>/core.md
skills/<name>/codex/SKILL.md
skills/<name>/claude/SKILL.md
config.toml
install.sh
```

설치 시 `~/.agents/skills/<name>`과 `~/.claude/skills/<name>`을 각 래퍼 디렉터리에 연결합니다. Claude Desktop/Cowork의 계정 스킬 업로드는 이 설치 방식의 범위 밖입니다.

## 설정

설치 시 없는 경우에만 로컬 `config.toml`을 생성합니다. 이 파일은 Git에서 제외됩니다. 스킬별 설정은 해당 스킬 이름의 TOML 테이블에 작성합니다.

## 스킬 추가

`skills/<name>/core.md`에 공통 지침을 작성하고 각 플랫폼의 `SKILL.md`에 메타데이터와 호출 방법, 공통 본문을 읽는 지시를 둡니다. 이후 `./install.sh`를 다시 실행합니다.
