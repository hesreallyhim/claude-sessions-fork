Start a new development session by creating a session file in `.claude/sessions/`, following the template in `../sessions/.session-template.md`. The name of the session is the value given at the bottom inside `<NAME>`, followed by `.md` (Markdown file). Sanitize the input so that it is POSIX compliant and if it's very long, sum it up into a few words. If no name is present below, select a random animal name from `../sessions/.animal-names` that does not correspond to an already-existing session, and name the file and the session as `<ANIMAL_NAME>.md`.

The session file should begin with:

1. Session name and timestamp as the title
2. Session overview section with start time
3. Goals section (ask user for goals if not clear)
4. Empty progress section ready for updates

After creating the file, create or update `.claude/sessions/.current-session` and write only the name of the session, and nothing else, to track the active session filename.

Confirm the session has started and remind the user they can:

- Update it with `/project:session-update`
- End it with `/project:session-end`

<NAME>$ARGUMENTS</NAME>
