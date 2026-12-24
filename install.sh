#!/usr/bin/env bash
set -u
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1
if [[ ! -d "$repo_root/skills" ]]; then
  printf '스킬 디렉터리가 없습니다: %s\n' "$repo_root/skills" >&2
  exit 1
fi
created=0
unchanged=0
removed=0
conflicts=0
errors=0

# noclobber preserves an existing file, including a symlink.
if [[ ! -e "$repo_root/config.toml" && ! -L "$repo_root/config.toml" ]]; then
  if ! (set -C; printf '# Local skill settings\n' > "$repo_root/config.toml"); then
    printf '설정 생성 실패: %s\n' "$repo_root/config.toml" >&2
    errors=$((errors + 1))
  fi
fi

shopt -s nullglob
for skill_dir in "$repo_root"/skills/*; do
  [[ -d "$skill_dir" ]] || continue
  name="$(basename "$skill_dir")"
  for platform in codex claude; do
    wrapper_dir="$skill_dir/$platform"
    [[ -e "$wrapper_dir" || -L "$wrapper_dir" ]] || continue
    if [[ ! -d "$wrapper_dir" || ! -f "$skill_dir/core.md" || ! -r "$skill_dir/core.md" || ! -s "$skill_dir/core.md" || ! -f "$wrapper_dir/SKILL.md" || ! -r "$wrapper_dir/SKILL.md" || ! -s "$wrapper_dir/SKILL.md" ]]; then
      printf '구성 오류: %s (core.md와 SKILL.md 확인 필요)\n' "$wrapper_dir" >&2
      errors=$((errors + 1))
      continue
    fi
    if [[ "$platform" == codex ]]; then
      base="$HOME/.agents/skills"
    else
      base="$HOME/.claude/skills"
    fi
    dest="$base/$name"
    if [[ -L "$dest" ]]; then
      if [[ "$(readlink "$dest")" == "$wrapper_dir" ]] || [[ -d "$dest" && "$(cd "$dest" && pwd -P)" == "$wrapper_dir" ]]; then
        printf '유지: %s\n' "$dest"
        unchanged=$((unchanged + 1))
        continue
      fi
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
      printf '충돌: %s (기존 항목 보존, 수동 확인 필요)\n' "$dest" >&2
      conflicts=$((conflicts + 1))
      continue
    fi
    if mkdir -p "$base" && ln -s "$wrapper_dir" "$dest"; then
      printf '연결: %s -> %s\n' "$dest" "$wrapper_dir"
      created=$((created + 1))
    else
      printf '연결 실패: %s\n' "$dest" >&2
      errors=$((errors + 1))
    fi
  done
done

# Remove only obsolete links whose target is this checkout's wrapper path.
for platform in codex claude; do
  if [[ "$platform" == codex ]]; then
    base="$HOME/.agents/skills"
  else
    base="$HOME/.claude/skills"
  fi
  for dest in "$base"/* "$base"/.[!.]* "$base"/..?*; do
    [[ -L "$dest" ]] || continue
    name="$(basename "$dest")"
    target="$(readlink "$dest")" || { errors=$((errors + 1)); continue; }
    expected="$repo_root/skills/$name/$platform"
    [[ "$target" == "$expected" ]] || continue
    # Preserve links while the platform directory exists, even during edits.
    [[ ! -e "$expected" && ! -L "$expected" ]] || continue
    if rm "$dest"; then
      printf '이전 링크 제거: %s\n' "$dest"
      removed=$((removed + 1))
    else
      printf '링크 제거 실패: %s\n' "$dest" >&2
      errors=$((errors + 1))
    fi
  done
done
printf '연결 %s / 유지 %s / 제거 %s / 충돌 %s / 오류 %s\n' "$created" "$unchanged" "$removed" "$conflicts" "$errors"
(( conflicts == 0 && errors == 0 ))
