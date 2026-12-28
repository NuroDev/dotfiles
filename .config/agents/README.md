# Agent config

This directory holds one instruction doc and one set of skills for Claude Code. Content lives here; the symlinks and CLI registries that put it in place live in [`nurodev/config`](https://github.com/nurodev/config) under `config/agents.yml` and `tasks/agents.yml`.

`config/agents.yml` in nurodev/config lists the skills and plugins the playbook puts in place. The playbook symlinks each skill named in `agent_skills` from `skills/` here into `~/.claude/skills/`, and runs `claude plugin install` for each plugin in `claude_plugins`. It does not fetch or pin third-party skills, so this repo holds the skill files I own or vendor, and I update vendored copies by hand. The Capy Drive copy of pstack is not in that file.

## What's tracked

- **`AGENTS.md`** holds my global coding standards. It is the single source of truth; edit this file and nothing downstream of it.
- **`skills/`** holds skills shared across projects, one directory each.

## How Claude reads it

`~/.claude/CLAUDE.md` imports the instruction doc with `@../.config/agents/AGENTS.md`, and skills are symlinked into `~/.claude/skills/`.

The import is relative on purpose. `../.config/agents/` resolves correctly both from `~/.claude/` and from `~/dotfiles/.claude/`, so it works whether or not Claude reaches the file through its symlink. That is also why the playbook keeps a `~/.config/agents` symlink pointing here.

Claude-only rules go in `.claude/CLAUDE.md` in this repo, below the import line. Claude reads the imported file first, then the rest.

Claude Code loads user instructions (`~/.claude/CLAUDE.md`, and its imports) before project ones, and reads a project `AGENTS.md` when that project has no `CLAUDE.md` of its own.

## Where each skill comes from

| Source | Skills | Where the files live | How they get installed |
| --- | --- | --- | --- |
| Vendored | `anatomy`, `apple-design`, `asd-ste100`, `break-ui`, `dimensional-icons`, `emil-design-eng`, `mobile-native`, `security-audit` | `skills/` in this repo, copied from upstream with a pin (see [Vendored skills](#vendored-skills)) | The playbook symlinks each one into `~/.claude/skills/` |
| Generated | `rex` | `skills/rex` in this repo, written by `rex skill setup` (see [Generated skills](#generated-skills)) | The playbook symlinks it into `~/.claude/skills/` |
| Claude plugin | pstack, cloudflare and the others in `claude_plugins` | The plugin's marketplace, never copied here | The playbook runs `claude plugin install` for each one |
| Capy Drive copy | pstack skills | Capy Drive user scope (`user-ben-dixon/skills`) | Nothing installs them. I copy and update them by hand, and no playbook step or make target manages them |

## Vendored skills

I copy these skills in rather than install them from a marketplace. Re-vendor by copying the upstream directory over the local one.

| Skill | Upstream | Pinned at | License |
| --- | --- | --- | --- |
| `anatomy` | [wheresryan22/anatomy](https://github.com/wheresryan22/anatomy) | `1482e84` | MIT, in the skill directory |
| `apple-design` | [emilkowalski/skills](https://github.com/emilkowalski/skills) | `64eb3de` | MIT, in the skill directory |
| `asd-ste100` | [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) | `d0840dc` | MIT, in the skill directory |
| `break-ui` | [emilkowalski/skills](https://github.com/emilkowalski/skills) | `64eb3de` | MIT, in the skill directory |
| `dimensional-icons` | [batuhankarasakal/Skills](https://github.com/batuhankarasakal/Skills) | `1d9d526` | MIT, in the skill directory |
| `emil-design-eng` | [emilkowalski/skills](https://github.com/emilkowalski/skills) | `64eb3de` | MIT, in the skill directory |
| `mobile-native` | [emilkowalski/skills](https://github.com/emilkowalski/skills) | `64eb3de` | MIT, in the skill directory |
| `security-audit` | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | `c1c8a8c` | MIT, in the skill directory |

`emilkowalski/skills` ships no `.claude-plugin/marketplace.json`, so there is no plugin to install. I evaluated the `skills` CLI and Sentry's dotagents, and use neither, because each writes into `~/.claude/skills` itself and conflicts with the playbook's links. I vendored four of the repo's twenty skills. `emil-design-eng` is the superset of the animation advice and the `animate*` / `review-animations` family restates it, while `animate-expo` and `write-swift` target React Native and Swift. The four `SKILL.md` files cross-reference skills that are not installed, so those pointers go nowhere.

`anatomy` is the whole upstream repo, because the repo root is the skill. I left out the files only the repo uses: `README.md` and the other community docs, `.github/`, `.gitattributes`, `.gitignore`, `agents/openai.yaml`, `evals/`, `tests/` and the `scripts/*.test.mjs` regression tests. Re-vendor with the same exclusions. The example pages and PDFs stay in, because `SKILL.md` sends the agent to the examples, and their builds rewrite the committed pages when the PDFs are missing.

`asd-ste100` is also a whole upstream repo. I left out `README.md` and `.claude-plugin/`. Re-vendor with the same exclusions. Upstream also ships as a Claude Code plugin, but I vendor it so that the version stays pinned.

Cloudflare's platform skills are not vendored. They come from the `cloudflare@cloudflare` plugin, declared in `config/agents.yml`, which also brings the Cloudflare API MCP server. Matt Pocock's skills are not vendored either. `mattpocock-skills@claude-plugins-official` carries all 27 of them and updates itself.

## Generated skills

These skills come from a CLI rather than an upstream repo, so there is no commit to pin. Refresh by letting the tool reinstall it.

| Skill | Generated by | Refresh with |
| --- | --- | --- |
| `rex` | Rex CLI (`rex skill setup`) | `rex skill setup --agent claude` |

`rex`'s stub is a pointer. It tells Claude to run `rex __internal skill`, so the real guide comes from the installed binary. Its text is version-coupled to that binary, and the current one includes a `--feature-session-naming` flag. That is why the stub goes stale on a Rex upgrade, and why you must not hand-edit it.

`rex skill setup` also writes a `SessionStart` hook into `~/.claude/settings.json`, and `rex skill status` reports both halves. `config/agents.yml` declares the hook in `claude_settings`, so the playbook owns it. Keep that command string in step with the installed Rex, and re-run setup here only to regenerate the stub.

Because the skill is symlinked out of this repo, `rex skill setup` writes *through* the symlink and dirties the working tree. That is the intended refresh path, not a bug. It recognises its own stub by `metadata.rex-stub` and leaves a foreign skill of the same name alone. It also writes a second copy to `~/.agents/skills/rex`, which is a real directory outside this repo that the playbook does not manage.

The playbook does not provision the Rex app or its `rex` binary, so a fresh machine has the skill without the CLI. The hook no-ops safely (`|| true`); the skill does not.

## What's not tracked and why

`~/.claude.json` is app-written and holds account state, so it stays local. `~/.claude/settings.json` is app-written too. `config/agents.yml` in the config repo declares the keys I care about, and the playbook merges them into the live file, so whatever the app owns survives.

Skills and plugins synced from a claude.ai account (`~/.claude/skills/synced/`, `~/.claude/plugins/synced/`) are account-side config. They come back on login, not from the playbook.
