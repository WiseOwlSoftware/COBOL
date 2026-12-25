      *>--- conformance-case
      *> id: figuratives_of_special_names_are_native
      *> rules: [2002-GR-12.2.6.3-10, 2014-GR-12.3.6.3-10,
      *>    GR-12.3.7.4-10, 2014-FMT-12.3.5.1,
      *>    2014-GR-8.3.1.2.5.3-1, 2002-GR-8.3.1.2.5.3-1,
      *>    2002-GR-12.2.6.3-9, 2014-GR-12.3.6.3-9, GR-12.3.7.4-9,
      *>    GR-8.3.3.6.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.3 GR10: "When specified as literals in the
      *> SPECIAL-NAMES paragraph, the figurative constants HIGH-VALUE
      *> and LOW-VALUE are associated with those characters having the
      *> highest and lowest positions, respectively, in the native
      *> national collating sequence, when the NATIONAL phrase is
      *> specified, or in the native alphanumeric collating sequence
      *> otherwise."
      *> The program collating sequences put the native highest
      *> character first and the native lowest one second. In the
      *> procedure division LOW-VALUE is therefore the native highest
      *> one (§2002:8.3.1.2.5): it is in the class of HIGH-VALUE and not
      *> in that of LOW-VALUE. FIGLOW, a source unit of its own, has no
      *> such clause and gives the native lowest characters, which are
      *> in the class of LOW-VALUE. A compiler that reads the figurative
      *> constants of the paragraph by the program collating sequence
      *> has the classes the other way round.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGNATV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AQ NQ.
       SPECIAL-NAMES.
           ALPHABET AQ IS HIGH-VALUE LOW-VALUE
           ALPHABET NQ FOR NATIONAL IS HIGH-VALUE LOW-VALUE
           CLASS AH IS HIGH-VALUE
           CLASS AL IS LOW-VALUE
           CLASS NH FOR NATIONAL IS HIGH-VALUE
           CLASS NL FOR NATIONAL IS LOW-VALUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 N PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LOW-VALUE TO X
           IF X IS AH DISPLAY "HIGH" ELSE DISPLAY "NOT HIGH" END-IF
           IF X IS AL DISPLAY "LOW" ELSE DISPLAY "NOT LOW" END-IF
           CALL "FIGLOW" USING X N
           IF X IS AH DISPLAY "HIGH" ELSE DISPLAY "NOT HIGH" END-IF
           IF X IS AL DISPLAY "LOW" ELSE DISPLAY "NOT LOW" END-IF
           MOVE LOW-VALUE TO N
           IF N IS NH DISPLAY "N HIGH" ELSE DISPLAY "N NOT HIGH" END-IF
           IF N IS NL DISPLAY "N LOW" ELSE DISPLAY "N NOT LOW" END-IF
           CALL "FIGLOW" USING X N
           IF N IS NH DISPLAY "N HIGH" ELSE DISPLAY "N NOT HIGH" END-IF
           IF N IS NL DISPLAY "N LOW" ELSE DISPLAY "N NOT LOW" END-IF
           STOP RUN.
       END PROGRAM FIGNATV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGLOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X.
       01 N PIC N.
       PROCEDURE DIVISION USING X N.
       LOW-P.
           MOVE LOW-VALUE TO X
           MOVE LOW-VALUE TO N
           GOBACK.
       END PROGRAM FIGLOW.
