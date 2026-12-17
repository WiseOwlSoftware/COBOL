- **D-VALIDATE-CLASS-NON-CHARACTER — a group's CLASS clause over a subordinate item that holds no characters.** A CLASS
  clause written for a group applies to each subordinate elementary item (`§2023:13.18.11.4 GR4`), and it checks "each
  character of the value of the data item as described in 8.8.4.4, Simple class condition" (GR3). An item whose usage is
  neither display nor national (binary, packed-decimal, floating-point, index, pointer and the rest) holds no characters, and
  the class condition is defined over such an item only for NUMERIC over a numeric item (`§2023:8.8.4.4.3 SR3`, `SR8`). WiseOwl
  COBOL applies the group's test to such an item only where the class condition defines it: NUMERIC over a numeric item is
  the class condition over the item itself (`§2023:8.8.4.4.4 GR3 n) 1. b.` and `c.`: a finite value for a standard
  floating-point usage; otherwise a valid representation for the usage, within the PICTURE's range). Every other class word,
  class-name and alphabet-name leaves the item unchecked, because no character of it is there to test. Stage one already checks a
  numeric item by the same NUMERIC test (`docs/rearchitecture/DESIGN-validate-facility.md` section 4), and an item invalid on
  format undergoes no content check (`§2023:14.9.50.4 GR5`), so the group's NUMERIC test holds for every such item that reaches
  stage three. Decided by the precedence of CLAUDE.md rule 1: the text does not decide it, and neither GnuCOBOL nor the IBM or
  Micro Focus compilers implement the VALIDATE statement. Witnesses:
  `conformance:cases/13.18.11-CLASS/pb7235-group-class-non-character-subordinate` and
  `conformance:cases/13.18.11-CLASS/pb7235-group-class-standard-float-subordinate`.
