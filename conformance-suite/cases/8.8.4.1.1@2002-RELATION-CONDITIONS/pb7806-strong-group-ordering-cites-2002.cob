      *>--- conformance-case
      *> id: pb7806-strong-group-ordering-cites-2002
      *> rules: [2002-SR-8.8.4.1.1.2-4, 2014-SR-8.8.4.1.1.2-4,
      *>    SR-8.8.4.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7806-strong-group-ordering-cites-2002-control
      *>---
      *> ISO 2002 8.8.4.1.1.2 SR4: "Strongly-typed group items that
      *> contain elementary items of class boolean, pointer, or
      *> object-reference may be compared only for equality or
      *> inequality." The message names the classes of that rule; the
      *> 2023 rule (8.8.4.2.3 SR4) adds the message-tag, a class 2002
      *> does not have.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-T TYPEDEF STRONG.
          05 PX USAGE POINTER.
       01 T1 TYPE P-T.
       01 T2 TYPE P-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF T1 > T2 DISPLAY "GT" ELSE DISPLAY "LE" END-IF
           STOP RUN.
