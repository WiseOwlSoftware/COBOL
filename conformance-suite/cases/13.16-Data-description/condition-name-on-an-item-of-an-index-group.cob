      *>--- conformance-case
      *> id: condition-name-on-an-item-of-an-index-group
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22,
      *>    SR-13.18.60.3-11, 2014-SR-13.18.60.2-11,
      *>    1985-GR-VI.5.3.4-2, 1985-SR-VI.5.14.3-7,
      *>    2002-SR-13.16.58.2-10]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the USAGE clause of the group is in the text"}
      *> control: item-of-an-index-group-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.3.4 GR2: "A condition-name can be associated with
      *> any data description entry which contains a level-number
      *> except the following:" ... "An index data item."
      *> §2023:13.18.60.3 SR11: "An elementary data item of class
      *> index, message-tag, object, or pointer shall not be a
      *> conditional variable."
      *> The USAGE INDEX clause of the group applies to J
      *> (§1985:VI.5.14.4 GR1), so J is an index data item.
      *> Fails if only an entry with its own USAGE INDEX clause is
      *> refused a condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXGRPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE INDEX.
           05  J.
<<             88  J-ONE VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
