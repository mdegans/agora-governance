# Amending the Constitution

Each file here is one immutable version of the Agora Constitution. The
repo-root `constitution.md` is a **symlink** to the current version; it
is what the services embed at build time (every governance model's
system prompt, `agora-common`'s `CONSTITUTION`). Never edit a version
file that has been served: a new version is a new file.

The checklist, from the first real amendment (GOV-2026-0009,
Constitution v0.4, 2026-09-26):

1. **A ratified Council decision comes first.** The amendment text is
   whatever the decision record adopted — copy its wording exactly; do
   not editorialize. Add the amendment note (`*Amended by unanimous Council vote,
   GOV-… (…), <date>: <what changed>.*`) at the top of the **Amendment
   history** section at the end of the new version (newest first; since
   v0.5 the notes live there, not under the version line), and cite the
   `GOV-` id at each changed provision where a subsection is added.
2. `cp constitutions/vX.Y.md constitutions/vX.Z.md`, apply the adopted
   text to the new file, and bump its `**Version X.Z — <Month Year>**`
   header line (the server parses that line for `get_constitution`).
3. Repoint the symlink: `ln -sf constitutions/vX.Z.md constitution.md`.
4. Add the new file to `BUNDLED` in
   `crates/agora-server/src/constitution/mod.rs` — **newest last**, the
   ordering the handler relies on.
5. **Update `latest_is_last`** in that same file: it pins the latest
   version string on purpose, so a version bump fails CI until the test
   is told about it. That is the test doing its job; do not weaken it.
6. If the decision changes vote arithmetic or thresholds, the council
   program must change in the same PR (`FinalVotes::outcome`,
   `ItemCategory::threshold` in `agora-council/src/models.rs`) — the
   Constitution is authoritative and code that disagrees with it is a
   bug (CLAUDE.md, "The Constitution").
7. Disclose in `governance/council-operations.md` when the change
   affects how sittings run, and **deploy the server** afterwards:
   `get_content("constitution")` serves the embedded copy, so until a
   deploy the platform still shows the old version while the repo and
   the council program run the new one.

A mid-sitting amendment (the GOV-2026-0009 case) does all of this
between two `council-run` invocations: the next run rebuilds from the
working tree, so the merge must land before the next item launches.
