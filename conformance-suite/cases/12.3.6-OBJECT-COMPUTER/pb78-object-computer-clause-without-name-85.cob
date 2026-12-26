      *>--- conformance-case
      *> id: pb78-object-computer-clause-without-name-85
      *> rules: [FMT-12.3.6.2, 1985-FMT-VI.4.4.2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb78-object-computer-clause-without-name-85-control
      *>---
      *> §1985:VI.4.4.2 prints OBJECT-COMPUTER. [ computer-name
      *> [ MEMORY SIZE ... ] [ PROGRAM COLLATING SEQUENCE IS
      *> alphabet-name-1 ] . ]: both phrases stand inside the bracket
      *> that opens with the required computer-name, so a phrase
      *> without the name is not a form of 1985. §2023:12.3.6.2 (from
      *> 2002) makes the name optional. The marked entry is the
      *> PROGRAM COLLATING SEQUENCE phrase alone.
      *> Fails if the computer-name is optional at 85 too.
      *> kb/Work PB78.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB78N85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
