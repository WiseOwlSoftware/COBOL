      *>--- conformance-case
      *> id: numeric-item-first-with-an-object
      *> rules: [2002-SR-8.8.4.1.1.2-5, 2014-SR-8.8.4.1.1.2-5,
      *>    SR-8.8.4.2.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: numeric-item-first-with-an-object-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.3 SR5 (§2002:8.8.4.1.1.2 SR5, §2014:8.8.4.1.1.2
      *> SR5), format 3: "Identifier-3 and identifier-4 shall
      *> reference data items of class" object or pointer (2023: or
      *> message-tag). O1 is of class object, so the marked relation
      *> is of format 3, and its first operand is a numeric item.
      *> Fails if only the second operand is held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE.
       01  O2 USAGE OBJECT REFERENCE.
       01  N1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET O1 TO NULL
           SET O2 TO NULL
<<         IF N1 = O1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF N1 = 1
               DISPLAY "N1 IS 1"
           END-IF
           STOP RUN.
