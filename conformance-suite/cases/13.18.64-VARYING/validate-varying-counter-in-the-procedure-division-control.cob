      *>--- conformance-case
      *> id: validate-varying-counter-in-the-procedure-division-control
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR2 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "This definition of data-name-1 may be referenced
      *> only within the current entry or a subordinate entry."
      *> The control of
      *> validate-varying-counter-in-the-procedure-division: the
      *> DISPLAY statement refers to the first item of the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  T PIC X OCCURS 3 VARYING K.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "123" TO REC
           VALIDATE REC
           DISPLAY T (1)
           STOP RUN.
