- **D-SCREEN-TRUNCATED-INPUT — an input item truncated at the end of the line (§2023:13.18.14.4 GR19)**:
  "the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist and the field is truncated at the end of the line" (§2023:13.18.14.4 GR19),
  and the transfer of §2023:14.9.1.4 GR22 has no partial form. **Only the visible positions can be keyed; the rest of the
  field keeps its initial value, and the whole field is transferred.** <!-- maintainers: Design: `docs/rearchitecture/DESIGN-screen-facility.md`
  section 2.14 row U8. -->
