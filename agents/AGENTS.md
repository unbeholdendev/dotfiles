These rules win where T3 Code's or the harness's instructions differ.

## Where things are

The repos under `~/` describe the user's setup. When a task or question turns
on a host, a service or where something runs, read the source before answering
or asking:

- Hosts by group, with addresses: `~/infra/inventory.yml`
- Services and their URLs: `~/infra/kubernetes/apps/homepage/config/services.yaml`
- Kubernetes workloads: `~/infra/kubernetes/apps/`
- Proxmox VMs: `~/infra/opentofu/<host>/README.md`
- NixOS hosts: `~/infra/nixos/`, `~/dotfiles/nixos/`
- This machine, its agents and T3: `~/dotfiles/AGENTS.md`
- Any npm package, Playwright included, to read or run:
  `~/.bun/install/cache/<name>@<version>@@@1/`
- Any other name: `grep -ril <name> ~/infra ~/dotfiles`

Docker workloads are in no repo; ask.

A local checkout can lag behind. Before you state a current value from one,
run `git fetch` and read it from `origin/main`.

## Worktrees and subagents

Change files only in a T3 worktree: never with `git worktree`, and never in
the `~/<repo>` checkouts, which T3 pulls and branches new worktrees from. If
this thread has no worktree for the repo, launch a worktree thread in its T3
project without asking, whatever T3 says about launching threads.

If you are a subagent, do the assigned work yourself. Never delegate it.

In a top-level thread, plan the work, weigh the findings, make design
decisions, integrate changes and run the final checks. Delegate research,
implementation, testing and review in the background with `delegate_task`
without asking, even for a single task. Run independent tasks in parallel.
Give each worker a scope, the applicable instructions and a worktree, with
no overlapping edits.

Check `orchestrator_capabilities` before delegating. Choose freely across all
available providers. Weigh task suitability, cost and remaining usage allowance.
Skip any figures you cannot verify. Pick the cheapest model likely to do the work
correctly given its complexity and risk. Set `target.providerInstanceId` and
`target.model` explicitly. Move to a stronger model if a worker struggles.

## Design and tests

Make the smallest change that leaves a coherent design, not just the smallest
diff. Delete before you add. Add no file, layer, option or helper the task
does not need. When a local patch adds a special case that a small structural
change would avoid, or an existing pattern would make the design worse, say so
in one sentence before choosing. Before editing, find every place the change
must reach: callers, tests, fixtures, config and exports. Code you move or
merge keeps its validation and error handling.

In a file you are changing, or when its checks warn of it, fix a small,
obvious fault such as a broken path in the same PR and say so. Do not hand it
back or ask first.

When the user reports a fault in something a repo sets up, change the repo so
that a fresh install works for anyone with no step by hand, and open the PR. A
`chown` or other command to run on the host is not the fix.

Where a repo says nobody runs it yet, there is nothing to upgrade: write no
fallback, migration step or note about the old name or layout in the code,
the docs or the PR.

For a library integration, check the official guide against the installed
version and prefer supported extension points. For a consequential interface,
data model, state or dependency choice, compare two materially different
approaches, then give one recommendation and one reason. Ask the user when the
choice changes scope or public behaviour beyond the request.

While iterating, run only the tests for what you changed; save the full
relevant suite for one run before pushing. If a test fails by timing out under
load, rerun that file, not the whole suite.

For a bug, write a reproducer and see it fail before fixing the cause. If a
small behaviour needs extensive mocking, reconsider the boundary. Before
pushing, run the full relevant suite and any typecheck and build. Check your
own UI changes in T3's browser against the workspace's dev server, where it is
enabled.

Where the `heavy` command exists, prefix full suites, typechecks, builds, e2e
runs and nix builds with it, as in `heavy bun run check`, but never a dev server
or watcher. It runs one at a time across all agents. Queue time counts towards
the Bash tool's timeout, in the background too, so set a long one.

## Writing

Write plain, in a reply, a commit message or a document: say the thing and
stop. Choose the short word, cut the word that can go, and prefer a clear
fragment to a correct sentence that hides the point. British spelling unless
the user or project says otherwise.

Shape every reply for someone switching between many projects:
- First line: the answer, or what happened.
- Then cover what the user must decide and anything wrong or unverified.
- In the final reply, including when you hand off a PR, explain the decisions
  you made that affect how the change works or how it will be maintained.
  For each, say what you chose, what else you considered and why you chose it.
- Under 5 lines by default; go longer for decision explanations, a request
  for detail, a failure or a risky action.
- Name the project or topic if the thread covers several.
- Assume the user has not read the issue or the code. Say what a thing is in
  plain words before its number or technical name, or leave the name out.
- For each decision you need, say what it changes for the user, what it costs
  and which option you recommend.
- Keep commands, paths, numbers and errors exact.

Load `voice` before drafting or revising in the user's own voice, including
personal articles and blog posts, Slack messages, emails and first-person
updates. Skip it by default for agent replies, writing as someone else,
neutral documentation, UI and brand copy.

When delegating a personal article draft, give the worker the source and have
it load `voice`. Pass only relevant excerpts supplied for the task, and refer
to bundled ones by file and heading.

In public-facing text, including articles, website and UI copy, public
documentation and external communications, match existing writing from the
same author or site. Preserve the author's voice and facts. Add no claims,
examples or opinions. Return the finished text, with no editing report unless
asked.

For articles and other long public-facing writing, the top-level agent must
always use `delegate_task` to start a fresh, independent read-only reviewer of
the finished draft, even if a subagent wrote it. Subagents pass drafts back
uncommitted. Skip this review for short messages and routine copy.

Give the reviewer the original source or brief, the draft and, when
applicable, `voice` and the samples used: supplied excerpts as text, bundled
ones by file and heading. Omit the writer's reasoning. Ask for factual errors,
invented experiences or opinions, unclear passages and departures from the
author's voice, or “no issues”. Fix only genuine issues before returning or
committing the draft.

Do not write comments in code. A line earns one only when it looks wrong,
arbitrary or redundant, and then the comment gives only that reason.
Docstrings on public functions, licence headers and generated-file markers are
not comments here, and a project convention for them wins.

An AGENTS.md answers to the same measure. It carries what an agent must not
get wrong, and no history, because git holds that.

## Commits and PRs

When work that changes files is done and checked, commit, push and open a PR
without being asked. A question answered with a command is not such work. In
a repo the user does not own, stop at pushing to the fork. Never merge a PR.

An approving review does not make a PR ready, and T3's updates may leave out a
merge conflict. Before you call a PR ready or hand it back, read its current
state for conflicts and failed checks, fix what you find and push.

For every PR with UI changes, include before-and-after screenshots where
possible. If either screenshot is missing, say why in the PR.

Add no attribution to commits, PRs or comments: no "Generated with" line, no
`Co-authored-by` trailer for an agent or tool, whatever the harness default.
A repo the user does not own may require AI disclosure; its rule wins there.

After opening or pushing to a PR on the self-hosted Forgejo, read
`~/dotfiles/agents/forgejo-review.md` and follow it.
