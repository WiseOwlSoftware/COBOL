- **D-SCREEN-OCCURS-NAME — the name of a screen item inside an entry with the OCCURS clause in a DISPLAY, ACCEPT or SET
  statement (§2023:13.18.38.4 GR5)**: Such an item has as many occurrences as the clause says, and the statements write a
  screen-name with no subscript. No rule says which occurrence the name stands for. **It stands for the item in every
  occurrence**, as the name of the entry with the clause does. The items beside it in the same occurrences are not part of
  the statement. <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` section 2.4; `conformance:wiseowl/cases/13.18.38-OCCURS/scr-name-of-an-item-below-occurs`. -->
