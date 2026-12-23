*>--- conformance-case
*> id: pb8021-index-subscript-zero-of-a-condition-name
*> rules: [FMT-8.4.2.3.2, SR-5.5-1, 2002-FMT-8.4.1.2.1, 2014-FMT-8.4.1.2.1, 2002-SR-5.4-1, 2014-SR-5.5-1]
*> source-format: free
*> portable: unverified
*>---
*> Integer-1 of index-name-1 [ { + | - } integer-1 ] (§2023:8.4.2.3.2; §2014:8.4.1.2.1; §2002:8.4.1.2.1) "shall be
*> unsigned and nonzero unless otherwise specified in the associated rules" (§2023:5.5 SR1; §2014:5.5 SR1; §2002:5.4
*> SR1), and no rule of the subscript says otherwise: the subscript of the condition-name IS-B is refused, COBOL2386.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8021D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K0 CONSTANT AS 0.
       01 TB VALUE "ABC".
          05 T PIC X OCCURS 3 TIMES INDEXED BY IX.
             88 IS-B VALUE "B".
       PROCEDURE DIVISION.
           SET IX TO 1
           IF IS-B (IX + 00) DISPLAY "B" END-IF
           STOP RUN.
