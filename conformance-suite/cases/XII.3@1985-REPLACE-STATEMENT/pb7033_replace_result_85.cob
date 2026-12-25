      *>--- conformance-case
      *> id: pb7033_replace_result_85
      *> rules: [1985-GR-XII.3.4-5, 1985-GR-XII.3.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR5: "The text produced as a result of the
      *> processing of a REPLACE statement must contain neither a COPY
      *> statement nor a REPLACE statement." The legal form: the
      *> replacing text of the first REPLACE statement is the verb
      *> DISPLAY and the literal "REPLACED", neither of which is a COPY
      *> or REPLACE statement, so the statement SAY WHO. becomes
      *> DISPLAY "REPLACED". The REPLACE OFF statement that follows ends
      *> the effect of the first; the later SAY WHO is left as written
      *> and is declared as data names instead.
      *> The legs fail if the replacement is refused or not applied (no
      *> REPLACED line), or if it still applies after REPLACE OFF (the
      *> data-name use would then be refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SAY PIC X(3) VALUE "SAY".
       01  WHO PIC X(3) VALUE "WHO".
       PROCEDURE DIVISION.
       REPLACE ==SAY== BY ==DISPLAY==
               ==WHO== BY =="REPLACED"==.
       MAIN-PARA.
           SAY WHO.
       REPLACE OFF.
           DISPLAY SAY " " WHO.
           STOP RUN.
