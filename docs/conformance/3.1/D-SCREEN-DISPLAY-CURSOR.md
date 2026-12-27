- **D-SCREEN-DISPLAY-CURSOR — the cursor during a DISPLAY screen statement (§2023:9.2.4, Annex A.2 item 7)**:
  "During execution of a DISPLAY screen statement, the position and visibility of the cursor is undefined" (§2023:9.2.4).
  **Determination:** the cursor is hidden while the statement draws and is left after the last character drawn, where a
  following DISPLAY statement of the device format writes (A.1 item 59). <!-- maintainers: Design:
  `docs/rearchitecture/DESIGN-screen-facility.md` sections 2.14 (row U4) and 5.4. -->
