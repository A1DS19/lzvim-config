# lzvim-config — Context

This editor serves both host software and microcontroller projects.

**Project root**

The directory that anchors tools for the current project. It may differ from the directory where Neovim was launched.

**Compilation database**

The list of compiler commands for a particular build, including target flags, defines and header search paths.

**Board identifier (FQBN)**

The Arduino platform, architecture and board selection, optionally including board settings. A serial port identifies the connection separately.

**Review draft**

The editable buffer containing selected source lines and relevant diagnostics before the user decides whether to send them to Codex.
