- **D-SCREEN-FIRST-CONDITION — which condition EXCEPTION-STATUS reports when one screen statement sets several
  (§2023:14.9.11.4 GR13, §2023:14.9.1.4 GR22)**: One statement can set EC-SCREEN-LINE-NUMBER, EC-SCREEN-STARTING-COLUMN,
  EC-SCREEN-ITEM-TRUNCATED and EC-SCREEN-FIELD-OVERLAP for different items, and the text orders none of them. **The last
  exception status is the first condition detected in the order of declaration of the items, the conditions of placement
  before overlap**, so it names the first item to repair. <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` section 2.14
  row U7. -->
