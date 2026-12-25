      *>--- conformance-case
      *> id: cobol_words_undefine_function_name
      *> rules: [GR-7.3.10.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR3: after UNDEFINE the word "shall no longer
      *> be reserved or restricted in any way, and may be used as a
      *> user-defined intrinsic name". MAX names a function of the
      *> compilation group, which returns its argument plus 1. The
      *> intrinsic function would return the argument, 4.
      *> Fails if the definition is refused, or if the reference still
      *> means the intrinsic function.
       >>COBOL-WORDS UNDEFINE "MAX"
       IDENTIFICATION DIVISION.
       FUNCTION-ID. MAX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
       MAIN-P.
           COMPUTE R = A + 1
           GOBACK.
       END FUNCTION MAX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BCWM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE 4.
       01 W PIC 9.
       01 W-E PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MAX (V) TO W
           IF W = 5 DISPLAY "USER FUNCTION" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
       END PROGRAM P3BCWM.
