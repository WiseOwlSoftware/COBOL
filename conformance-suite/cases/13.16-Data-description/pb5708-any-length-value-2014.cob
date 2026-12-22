      *>--- conformance-case
      *> id: pb5708-any-length-value-2014
      *> rules: [SR-13.16.3-17, 2014-FMT-13.16.1, 2014-SR-13.16.2-17]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.16.2 SR17: "If the ANY LENGTH clause is specified, the
      *> only other clauses permitted are level-number, entry-name,
      *> PICTURE, USAGE, and VALUE" (§2023:13.16.3 SR17 the same), so L1
      *> conforms from 2014; COBOL-2002 lists no VALUE (§2002:13.14.2
      *> SR16) and refuses it (g2-any-length-value-refused).
      *> §2014:13.18.63.3 GR3: "In the linkage section, VALUE clauses
      *> take effect only during the execution of an explicit or
      *> implicit INITIALIZE statement", so L1 is first the argument
      *> "XYZ", then after INITIALIZE ... ALL TO VALUE it holds "A"
      *> padded with spaces to the argument's length: "A  ". L1 is WA,
      *> passed by reference, so WA then reads "A  " as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5708A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "PB5708B" USING WA
           DISPLAY "WA=[" WA "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5708B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X ANY LENGTH VALUE "A".
       PROCEDURE DIVISION USING L1.
           DISPLAY "L1=[" L1 "]"
           INITIALIZE L1 ALL TO VALUE
           DISPLAY "L1=[" L1 "]"
           GOBACK.
       END PROGRAM PB5708B.
       END PROGRAM PB5708A.
