      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_12_2
      *> rules: [1985-FMT-VI.6.12.2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.12.2 (THE ENTER STATEMENT). A refusal: an implementation
      *> "may include the ENTER statement or not, at the option of the
      *> implementor" (§1985:I.1.5.2.5.5), and WiseOwl does not provide it, so
      *> even the return word of the format, ENTER COBOL, is refused at 85
      *> with COBOL7240 (kb/Work PB5308); a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE".
           ENTER COBOL.
           DISPLAY "AFTER".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_12_3-1
      *> rules: [1985-SR-VI.6.12.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.12.3 SR1 (THE ENTER STATEMENT): "Language-name-1 is
      *> specified by the implementor". A refusal: WiseOwl specifies no
      *> language, so the ENTER of the program below, which names one, is
      *> refused at 85 with COBOL7240 rather than compiled to nothing, which
      *> ran the program as if the other-language routine had run (kb/Work
      *> PB5308).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ENTSR1.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     ENTER FORTRAN SUBRTN.
000600     DISPLAY "DONE".
000700     STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_12_3-2
      *> rules: [1985-SR-VI.6.12.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.12.3 SR2 (THE ENTER STATEMENT). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "START".
           GO TO P-END.
       P-OTHER.
           ENTER FORTRAN SUBRTN.
           GO TO SUBRTN.
       P-END.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_12_3-3
      *> rules: [1985-SR-VI.6.12.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.12.3 SR3 (THE ENTER STATEMENT): "The sentence ENTER
      *> COBOL must follow the last other-language statement". A refusal:
      *> the compiler has no other-language mode, so under WiseOwl's choice
      *> not to provide ENTER (§1985:I.1.5.2.5.5) both ENTER sentences below
      *> are refused at 85 with COBOL7240, and no other-language text is ever
      *> compiled in-line (kb/Work PB5308).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTTST.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE".
           GO TO P3.
       P2.
           ENTER FORTRAN SUBRTN.
           ENTER COBOL.
           DISPLAY "RETURNED".
       P3.
           DISPLAY "AFTER".
           STOP RUN.
