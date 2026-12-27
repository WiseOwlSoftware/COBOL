- **D-SCREEN-RESIZE — the size of the terminal changing during a screen statement (§2023:14.9.1.4 GR15)**: The operands of a
  screen statement "are evaluated once at the start of execution of the statement" (§2023:14.9.1.4 GR15). **The placement of
  the statement stands, and the screen is redrawn clipped to the new size**; the next statement is placed against the new size
  (D-SCREEN-TERMINAL-SIZE). <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` sections 2.14 (row U10) and 5.5. -->
