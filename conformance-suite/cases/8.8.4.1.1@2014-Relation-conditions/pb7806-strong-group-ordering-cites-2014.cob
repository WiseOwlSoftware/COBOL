      *>--- conformance-case
      *> id: pb7806-strong-group-ordering-cites-2014
      *> rules: [2014-SR-8.8.4.1.1.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO 2014 8.8.4.1.1.2 SR4: "Strongly-typed group items that
      *> contain elementary items of class boolean, pointer, or
      *> object-reference may be compared only for equality or
      *> inequality." The message names the classes of that rule; the
      *> 2023 rule (8.8.4.2.3 SR4) adds the message-tag, a class 2014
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
           IF T1 > T2 DISPLAY "GT" ELSE DISPLAY "LE" END-IF
           STOP RUN.
