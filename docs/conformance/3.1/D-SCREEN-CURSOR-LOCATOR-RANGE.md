- **D-SCREEN-CURSOR-LOCATOR-RANGE — a cursor position beyond line or column 999 (§2023:9.2.5, Annex A.2 item 9)**: The cursor
  locator holds a line and a column of three digits each (§2023:9.2.5). **Determination:** when the cursor stands at a line or
  a column greater than 999 the cursor locator is not stored and keeps its value. <!-- maintainers: Design:
  `docs/rearchitecture/DESIGN-screen-facility.md` section 2.14 row U6. -->
