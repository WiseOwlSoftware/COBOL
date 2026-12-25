      *>--- conformance-case
      *> id: national_sequence_without_a_clause_is_native
      *> rules: [2002-GR-12.2.5.3-10, 2014-GR-12.3.5.3-10,
      *>    GR-12.3.6.4-10, 2002-GR-14.5.2.1.1-p5,
      *>    2014-GR-14.6.2.1.1-p5, GR-14.6.2.2-p5, GR-12.3.7.4-9,
      *>    2014-GR-12.3.6.3-9, 2002-GR-12.2.6.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.3 GR10: with no PROGRAM COLLATING SEQUENCE clause
      *> in the source unit nor in one that contains it, "the initial
      *> program collating sequences are the native alphanumeric
      *> collating sequence and the native national collating sequence."
      *> In the procedure division HIGH-VALUE and LOW-VALUE are the
      *> characters of the highest and lowest position in the program
      *> collating sequence (§2002:8.3.1.2.5), in the CLASS clause those
      *> of the native one (§2002:12.2.6.3 GR10). The two are the same
      *> character here, in the outer program and in the contained one.
      *> NATWITH, a separate unit, has a clause that puts another
      *> character first, and its LOW-VALUE is that one. A compiler that
      *> has the alphanumeric sequence for national items, or keeps that
      *> of NATWITH, has another character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATNONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS NH FOR NATIONAL IS HIGH-VALUE
           CLASS NL FOR NATIONAL IS LOW-VALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "NATWITH"
           MOVE HIGH-VALUE TO N
           IF N IS NH DISPLAY "HIGH" ELSE DISPLAY "NOT HIGH" END-IF
           MOVE LOW-VALUE TO N
           IF N IS NL DISPLAY "LOW" ELSE DISPLAY "NOT LOW" END-IF
           CALL "NATIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC N.
       PROCEDURE DIVISION.
       IN-P.
           MOVE HIGH-VALUE TO M
           IF M IS NH DISPLAY "HIGH" ELSE DISPLAY "NOT HIGH" END-IF
           MOVE LOW-VALUE TO M
           IF M IS NL DISPLAY "LOW" ELSE DISPLAY "NOT LOW" END-IF.
       END PROGRAM NATIN.
       END PROGRAM NATNONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATWITH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NQ.
       SPECIAL-NAMES.
           ALPHABET NQ FOR NATIONAL IS N"Q" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N.
       PROCEDURE DIVISION.
       WITH-P.
           MOVE LOW-VALUE TO N
           IF N = N"Q" DISPLAY "Q" ELSE DISPLAY "NOT Q" END-IF
           GOBACK.
       END PROGRAM NATWITH.
