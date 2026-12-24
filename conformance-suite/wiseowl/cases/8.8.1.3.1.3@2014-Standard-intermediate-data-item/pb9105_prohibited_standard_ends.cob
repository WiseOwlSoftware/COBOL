      *>--- conformance-case
      *> id: pb9105_prohibited_standard_ends
      *> rules: [2014-DOC-A.1-63, 2014-GR-8.8.1.3.1.3.3-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9105. With INTERMEDIATE ROUNDING IS PROHIBITED an
      *> intermediate value that cannot be represented exactly sets
      *> EC-SIZE-TRUNCATION to exist and "the results of the
      *> operation are undefined" (§2014:8.8.1.3.1.3.3). Checking is
      *> off, so what follows is the implementor's (§2014:14.6.12.1.2
      *> rule 5), and determination D-FATAL-UNCHECKED ends the run
      *> unit: the operation has no value to go on with. A SIZE ERROR
      *> phrase keeps the statement going, with Y unchanged. ROUNDED
      *> MODE IS PROHIBITED is about the transfer to Y and does not
      *> make the run go on. A * A has 34 digits, two more than the
      *> item holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9105A.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC 9(3)V9(5) VALUE 4.
       01  A PIC 9(17) VALUE 99999999999999999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE Y = 1 / 4
           DISPLAY "EXACT " Y
           COMPUTE Y = 2 / 3
               ON SIZE ERROR DISPLAY "PHRASE " Y
           END-COMPUTE
           COMPUTE Y ROUNDED MODE IS PROHIBITED = A * A / 1.0E+32
           DISPLAY "NOT REACHED " Y
           STOP RUN.
