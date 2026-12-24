      *>--- conformance-case
      *> id: pb7861_capacity_register_hides_global_constant
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30,
      *>     GR-13.18.38.4-15, 2014-GR-13.18.38.3-15]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> kb/Work PB7861. SR30 forbids a second definition in "the
      *> source element". The container's GLOBAL constant CAPS is
      *> defined in another one, so the contained program may name its
      *> register CAPS, and there CAPS is the register (2014 8.4.5.2.1
      *> GR3, 2023 8.4.6.2.1 GR3: the nearest declaration): 2, then 5
      *> after SET. The container still reads its constant, 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7861C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CAPS CONSTANT IS GLOBAL AS 7.
       01  CAPS-E PIC X.
       PROCEDURE DIVISION.
           CALL "PB7861I".
           MOVE CAPS TO CAPS-E
           DISPLAY CAPS-E.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7861I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAPS FROM 2 TO 9.
       01 ED PIC 9.
       01  ED-E PIC X.
       PROCEDURE DIVISION.
           MOVE CAPS TO ED.
           MOVE ED TO ED-E
           DISPLAY ED-E.
           SET CAPS TO 5.
           MOVE CAPS TO ED.
           MOVE ED TO ED-E
           DISPLAY ED-E.
           EXIT PROGRAM.
       END PROGRAM PB7861I.
       END PROGRAM PB7861C.
