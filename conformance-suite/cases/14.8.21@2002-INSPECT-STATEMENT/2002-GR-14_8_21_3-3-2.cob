      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-3-2
      *> rules: [2002-GR-14.8.21.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR3, the arms that 2002-GR-14_8_21_3-3 does
      *> not have. a) An alphabetic, a boolean and a national
      *> identifier-1 are character-strings of their category. c) A
      *> national-edited item, and a numeric-edited or unsigned
      *> numeric one of usage national, are inspected as category
      *> national: 12021 has two of the character 2 (the item is of
      *> class numeric, so its literal is not a national one,
      *> §2002:14.8.21.2 SR4), "AB CD" one national space, " 7" two.
      *> d) "the original value of the sign is retained": -1201 with
      *> each 1 replaced by 3 is -3203.
      *> Identifiers 3 to 7 are treated the same way. The items
      *> inspected hold 12021. ID3 is -2 and matches as "2" (d); ID4
      *> is the unsigned number 0 (b); ID5 is -7 and replaces as "7";
      *> ID6 is -12 and ID7 the numeric-edited 89, so CONVERTING
      *> makes 1 an 8 and 2 a 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPGR3B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AL  PIC A(5) VALUE "ABACA".
       01 BO  PIC 1(5) VALUE B"10110".
       01 NA  PIC N(5) VALUE N"ABACA".
       01 NN  PIC 9(5) USAGE NATIONAL VALUE 12021.
       01 NED PIC NNBNN.
       01 NZ  PIC ZZ9 USAGE NATIONAL.
       01 S2  PIC S9(4) SIGN LEADING SEPARATE VALUE -1201.
       01 SE  PIC -9(4).
       01 X   PIC X(5) VALUE "12021".
       01 ID3 PIC S9 VALUE -2.
       01 ID4 PIC 9 VALUE 0.
       01 ID5 PIC S9 VALUE -7.
       01 ID6 PIC S99 VALUE -12.
       01 ID7 PIC Z9.
       01 C   PIC 9.
       01 CE  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO C
           INSPECT AL TALLYING C FOR ALL "A"
           MOVE C TO CE
           DISPLAY "ALPHABETIC " CE
           MOVE 0 TO C
           INSPECT BO TALLYING C FOR ALL B"1"
           MOVE C TO CE
           DISPLAY "BOOLEAN " CE
           MOVE 0 TO C
           INSPECT NA TALLYING C FOR ALL N"A"
           MOVE C TO CE
           DISPLAY "NATIONAL " CE
           MOVE 0 TO C
           INSPECT NN TALLYING C FOR ALL "2"
           MOVE C TO CE
           DISPLAY "NUMERIC NATIONAL " CE
           MOVE N"ABCD" TO NED
           MOVE 0 TO C
           INSPECT NED TALLYING C FOR ALL N" "
           MOVE C TO CE
           DISPLAY "NATIONAL-EDITED " CE
           MOVE 7 TO NZ
           MOVE 0 TO C
           INSPECT NZ TALLYING C FOR ALL N" "
           MOVE C TO CE
           DISPLAY "NUMERIC-EDITED NATIONAL " CE
           MOVE 0 TO C
           INSPECT X TALLYING C FOR ALL ID3
           MOVE C TO CE
           DISPLAY "IDENTIFIER-3 " CE
           MOVE 0 TO C
           INSPECT X TALLYING C FOR ALL ID3
               AFTER INITIAL ID4
           MOVE C TO CE
           DISPLAY "IDENTIFIER-4 " CE
           INSPECT S2 REPLACING ALL "1" BY "3"
           MOVE S2 TO SE
           DISPLAY "SEPARATE SIGN " SE
           INSPECT X REPLACING ALL ID3 BY ID5
           DISPLAY "IDENTIFIER-5 " X
           MOVE "12021" TO X
           MOVE 89 TO ID7
           INSPECT X CONVERTING ID6 TO ID7
           DISPLAY "IDENTIFIERS-6-7 " X
           STOP RUN.
