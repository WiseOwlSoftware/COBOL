- **D-SCREEN-ITEM-CONTENT — the content of a screen item between statements, and `INITIALIZE SCREEN SECTION`
  (§2023:11.9.10.4 GR3, §2023:14.6.2.3.2)**:
  "all data items in the screen section are initialized as indicated in the rules for initial state" (§2023:11.9.10.4 GR3),
  and those rules give a screen item only its attributes:
  "The attributes of screen items are set as specified in the screen description entry" (§2023:14.6.2.3.2). Every ACCEPT
  screen and DISPLAY screen statement gives each item its content anew (§2023:14.9.1.4 GR13, §2023:14.9.11.4 GR13), so no
  statement can observe a content that outlives a statement. **Determination:** no content of a screen item is kept between
  statements; the INITIALIZE clause's SCREEN target is accepted and stores nothing. An initial state resets every attribute a
  SET statement changed. <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` sections 2.11 and 2.14 (row U3). -->
