      *>--- conformance-case
      *> id: destination-second-item-not-global
      *> rules: [SR-13.18.18.3-3, 2014-SR-13.18.18.2-3,
      *>    2002-SR-13.16.17.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: destination_two_global_items
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR3 (§2014:13.18.18.2 SR3, §2002:13.16.17.2
      *> SR3): "If the subject of the entry is a global name, every
      *> data-name appearing in identifier-1 shall be a global name."
      *> The subject G-A is global, and so is the first destination,
      *> G-OK. The second, L-A, is not. A compiler that checks only the
      *> first identifier-1 of the clause accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTGL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-REC IS GLOBAL.
           05  G-A PIC X DESTINATION G-OK
<<             L-A.
       01  G-OK PIC X IS GLOBAL.
       01  L-A  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
