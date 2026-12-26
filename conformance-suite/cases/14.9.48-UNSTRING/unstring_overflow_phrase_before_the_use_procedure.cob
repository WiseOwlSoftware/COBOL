      *>--- conformance-case
      *> id: unstring_overflow_phrase_before_the_use_procedure
      *> rules: [2002-GR-14.8.44.3-16, 2014-GR-14.9.44.3-16,
      *>    GR-14.9.48.4-16]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.44.3 GR16c (§2014:14.9.44.3 GR16c, §2023:14.9.48.4
      *> GR16c): "If the ON OVERFLOW phrase is specified, control is
      *> transferred to imperative-statement-1"; GR16d: only "If the ON
      *> OVERFLOW phrase is not specified" does the execution continue
      *> by the rules for nonfatal exception conditions, which execute
      *> the USE procedure.
      *> Checking is on and the source has a USE procedure for
      *> EC-OVERFLOW-UNSTRING. SRC holds three fields and each UNSTRING
      *> statement has two receivers, so both overflow. The first has
      *> the phrase: its DISPLAY is executed and the procedure is not.
      *> The second has none: the procedure is executed.
      *> Fails if the procedure is executed for the first statement
      *> too, or in place of the phrase.
       >>TURN EC-OVERFLOW-UNSTRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSPHRUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(11) VALUE "AAA,BBB,CCC".
       01  R1 PIC X(3).
       01  R2 PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-UNSTRING.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," INTO R1 R2
               ON OVERFLOW DISPLAY "PHRASE"
           END-UNSTRING
           DISPLAY "AFTER THE FIRST"
           UNSTRING SRC DELIMITED BY "," INTO R1 R2
           END-UNSTRING
           DISPLAY "AFTER THE SECOND"
           STOP RUN.
