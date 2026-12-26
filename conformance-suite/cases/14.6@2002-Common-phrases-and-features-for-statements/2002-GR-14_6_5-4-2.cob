      *>--- conformance-case
      *> id: 2002-GR-14_6_5-4-2
      *> rules: [2002-GR-14.6.5-4, 2014-GR-14.7.5-4, GR-14.7.6-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.6 GR4 (§2014:14.7.5 GR4, §2002:14.6.5 GR4): items
      *> correspond only if "Neither data item contains an OCCURS,
      *> REDEFINES, or RENAMES clause or is of class index,
      *> message-tag, object, or pointer." (The older texts have no
      *> class message-tag.)
      *> P and MP correspond and are moved. Z1 has REDEFINES in the
      *> sending group and W2 in the receiving one; IX1 is of class
      *> index, PT and PP of class pointer (PT is a data-pointer, PP a
      *> program-pointer) and OB of class object. None of them is
      *> moved: Z1, V2 and IX1 keep their values, and PT, PP and OB of
      *> Q2 stay null, while those of Q1 are not.
      *> Fails if a pair of one of these kinds is moved: its line
      *> changes.
       IDENTIFICATION DIVISION.
       CLASS-ID. CORR4XC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CORR4XC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORR4X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CORR4XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTRREC IS TYPEDEF STRONG.
          05 PT USAGE POINTER.
          05 PP USAGE PROGRAM-POINTER.
          05 OB USAGE OBJECT REFERENCE.
          05 MP PIC X(3).
       01 GS.
          05 P   PIC X(2) VALUE "PP".
          05 Y1  PIC X(2) VALUE "BB".
          05 Z1  REDEFINES Y1 PIC X(2).
          05 W2  PIC X(2) VALUE "WW".
          05 IX1 USAGE INDEX.
       01 GR.
          05 P   PIC X(2) VALUE "pp".
          05 Z1  PIC X(2) VALUE "zz".
          05 V2  PIC X(2) VALUE "vv".
          05 W2  REDEFINES V2 PIC X(2).
          05 IX1 USAGE INDEX.
       01 Q1 TYPE PTRREC.
       01 Q2 TYPE PTRREC.
       01 N PIC 9.
       01 N-E PIC X.
       01 TGT PIC X.
       01 TB.
          05 TE PIC X OCCURS 9 INDEXED BY IDX.
       PROCEDURE DIVISION.
           SET IDX TO 2
           SET IX1 OF GS TO IDX
           SET IDX TO 5
           SET IX1 OF GR TO IDX
           SET PT OF Q1 TO ADDRESS OF TGT
           SET PT OF Q2 TO NULL
           SET PP OF Q1 TO ADDRESS OF PROGRAM "CORR4X"
           SET PP OF Q2 TO NULL
           INVOKE CORR4XC "NEW" RETURNING OB OF Q1
           SET OB OF Q2 TO NULL
           MOVE "AAA" TO MP OF Q1
           MOVE "BBB" TO MP OF Q2
           MOVE CORRESPONDING GS TO GR
           MOVE CORRESPONDING Q1 TO Q2
           DISPLAY "P=" P OF GR
           DISPLAY "Z1=" Z1 OF GR
           DISPLAY "V2=" V2 OF GR
           SET IDX TO IX1 OF GR
           SET N TO IDX
           MOVE N TO N-E
           DISPLAY "IX1=" N-E
           DISPLAY "MP=" MP OF Q2
           IF PT OF Q2 = NULL
               DISPLAY "PT=NULL"
           ELSE
               DISPLAY "PT=SET"
           END-IF
           IF PP OF Q1 = NULL
               DISPLAY "PP OF Q1=NULL"
           ELSE
               DISPLAY "PP OF Q1=SET"
           END-IF
           IF PP OF Q2 = NULL
               DISPLAY "PP=NULL"
           ELSE
               DISPLAY "PP=SET"
           END-IF
           IF OB OF Q2 = NULL
               DISPLAY "OB=NULL"
           ELSE
               DISPLAY "OB=SET"
           END-IF
           STOP RUN.
