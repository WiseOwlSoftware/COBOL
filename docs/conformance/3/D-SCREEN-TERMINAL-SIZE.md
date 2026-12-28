- **D-SCREEN-TERMINAL-SIZE — the number of lines and columns of the terminal (§2023:13.18.35.4 GR14, §2023:13.18.14.4 GR19)**:
  The rules of the LINE and COLUMN clauses test a position against the terminal's last line and last column, and the standard
  gives the terminal no size. **Wise Owl COBOL takes the size of the window at the start of each screen statement.** When no
  screen device reports a size (standard output is redirected, or a host embeds the run unit) the size is 24 lines by 80
  columns, or the `<lines>x<columns>` the environment variable `WISEOWL_COBOL_TERMINAL_SIZE` gives. The operands of a
  statement "are evaluated once at the start of execution of the statement" (§2023:14.9.1.4 GR15) and the size is read with
  them, so one statement is placed against one size. <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` sections 2.14
  (row I12) and 5.5. -->
