      *>--- conformance-case
      *> id: stop_run_optional_words_left_out
      *> rules: [FMT-14.9.42.2, 2014-FMT-14.9.38.1, 2002-FMT-14.8.38.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.42.2 (§2014:14.9.38.1, §2002:14.8.38.1): WITH and
      *> STATUS are optional words, so NORMAL may follow RUN and the
      *> status operand may follow NORMAL. Fails if either word is
      *> demanded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPOPTW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BEFORE THE END"
           STOP RUN NORMAL 0.
       NEVER-P.
           DISPLAY "AFTER THE END".
