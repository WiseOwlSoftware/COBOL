- **D-SCREEN-GROUP-POSITION — a LINE or COLUMN clause written on a group screen item (§2023:13.18.35.4 GR10,
  §2023:13.17.4 GR1)**: The text says of a group's clause only that it
  "establishes the starting coordinates for a screen item within a screen record" (§2023:13.18.35.4 GR10) and that
  "the clause that appears at the lowest level of the hierarchy is the one that takes effect" (§2023:13.17.4 GR1). **The
  group's clause sets the running position once, where the group begins**: the group's first elementary item that writes
  neither clause starts there, and each later item follows the defaults of the two clauses (§2023:13.18.35.4 GR13,
  §2023:13.18.14.4 GR16, GR17). No item inherits the clause: read as inherited, `01 G LINE 5.` would put every item without a
  COLUMN clause at column 1 ("A setting of COLUMN 1 is assumed", §2023:13.18.14.4 GR16). GnuCOBOL 3.2.0 places the items the
  same way. <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md` section 2.14 row U1. -->
