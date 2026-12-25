      *>--- conformance-case
      *> id: perform_common_without_the_word_when
      *> rules: [FMT-14.9.28.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.2, format 3, prints "[ WHEN COMMON EXCEPTION
      *> imperative-statement-4 ]" with the word COMMON alone
      *> underlined, while both words of WHEN OTHER are. So WHEN is an
      *> optional word there, as EXCEPTION is: COMMON EXCEPTION and
      *> COMMON alone introduce the phrase.
      *> §2023:14.9.28.4 GR17 and GR20: imperative-statement-2 is
      *> executed and then imperative-statement-4; the condition is
      *> nonfatal, so execution continues after the RAISE statement.
      *> Fails if the word WHEN is required before COMMON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFCNW.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               RAISE EXCEPTION EC-USER-A
               DISPLAY "AFTER-1"
           WHEN EC-USER-A
               DISPLAY "WHEN-1" END-DISPLAY
           COMMON EXCEPTION
               DISPLAY "COMMON-1"
           END-PERFORM
           PERFORM
               RAISE EXCEPTION EC-USER-A
               DISPLAY "AFTER-2"
           WHEN EC-USER-A
               DISPLAY "WHEN-2" END-DISPLAY
           COMMON
               DISPLAY "COMMON-2"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
