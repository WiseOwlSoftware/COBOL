*>--- conformance-case
*> id: pb8341_end_perform_written_by_replacing
*> rules: [GR-14.9.28.4-14]
*> accept: {from: 2023}
*> files: [PB8341L.cpy, PB8341M.cpy]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.28.4 GR14: "Immediately preceding the END PERFORM phrase,
*> there is an implicit POP ALL". The phrase is the one the text holds
*> after text manipulation (§2023:7.2.1), whatever wrote it: a REPLACE
*> statement or the REPLACING phrase of a COPY statement. Its line is
*> read in the format saved at the end of imperative-statement-1, though
*> the handler specified the other one. No exception occurs, so only
*> imperative-statement-1 of each PERFORM displays.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8341R.
PROCEDURE DIVISION.
MAIN-PARA.
REPLACE ==ENDPERF== BY ==END-PERFORM==
        ==CLOSE THAT ONE== BY ==END-PERFORM==
        LEADING ==FIN== BY ==END==.
*> A whole word.
PERFORM
  DISPLAY "ONE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER ONE"
ENDPERF
DISPLAY "FREE ONE"
*> Pseudo-text that takes two lines.
PERFORM
  DISPLAY "TWO"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER TWO"
CLOSE THAT
  ONE
DISPLAY "FREE TWO"
*> A part of a word.
PERFORM
  DISPLAY "THREE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER THREE"
FIN-PERFORM
DISPLAY "FREE THREE"
*> A phrase in library text that REPLACING writes.
PERFORM
  DISPLAY "FOUR"
WHEN EC-SIZE
COPY PB8341L REPLACING ==ENDLIB== BY ==END-PERFORM==.
DISPLAY "FREE FOUR"
*> A word that REPLACING writes and REPLACE makes the phrase of.
PERFORM
  DISPLAY "FIVE"
WHEN EC-SIZE
COPY PB8341L REPLACING ==ENDLIB== BY ==ENDPERF==.
DISPLAY "FREE FIVE".
>>SOURCE FORMAT IS FIXED
      * Fixed form saved and free form specified, in library text.
           COPY PB8341M.
000100     DISPLAY "FIXED SIX".
000200     STOP RUN.
