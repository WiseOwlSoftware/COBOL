      *>--- conformance-case
      *> id: pb8180_group_value_object_data
      *> rules: [GR-13.18.63.4-5, GR-13.18.63.4-4,
      *>    2002-GR-13.16.61.3-5, 2014-GR-13.18.63.3-5,
      *>    2002-GR-13.16.61.3-4, 2014-GR-13.18.63.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8180. The VALUE of a group over a numeric item in
      *> factory data, object data and a method's local storage.
      *> §2023:13.18.63.4 GR5: "the group area is initialized without
      *> consideration for the individual elementary or group items
      *> contained within this group"; GR4 c: the clause takes effect
      *> "when the object or runtime element is placed in initial
      *> state".
      *> DERIVATION: each item holds the two characters of its
      *> group's literal, F4, L4 and O4, read here by reference
      *> modification; no statement names a group.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8180K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FG VALUE "F4".
          05 FN PIC 9(2).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LG VALUE "L4".
          05 LN PIC 9(2).
       PROCEDURE DIVISION.
           DISPLAY "FN " FN (1:2) " LN " LN (1:2).
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OG VALUE "O4".
          05 N1 PIC 9(2).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OM.
       PROCEDURE DIVISION.
           DISPLAY "N1 " N1 (1:2).
           IF N1 IS NUMERIC DISPLAY "N1 NUMERIC"
             ELSE DISPLAY "N1 NOT NUMERIC".
       END METHOD OM.
       END OBJECT.
       END CLASS PB8180K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8180O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8180K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB8180K.
       PROCEDURE DIVISION.
           INVOKE PB8180K "NEW" RETURNING O
           INVOKE PB8180K "FM"
           INVOKE O "OM"
           STOP RUN.
       END PROGRAM PB8180O.
