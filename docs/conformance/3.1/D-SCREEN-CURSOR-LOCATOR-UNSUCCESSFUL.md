- **D-SCREEN-CURSOR-LOCATOR-UNSUCCESSFUL — the cursor locator after an unsuccessful ACCEPT screen statement (§2023:9.2.5,
  Annex A.2 item 8)**: After an unsuccessful ACCEPT screen statement
  "the value of the cursor locator is undefined" (§2023:9.2.5). **Determination:** the cursor locator is stored as the cursor
  stood when the statement ended; for CRT status 8000 and for the 9xxx values (A.1 item 41), where no cursor was placed in a
  field, it is not stored and keeps its value. <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` section 2.14 row U5. -->
