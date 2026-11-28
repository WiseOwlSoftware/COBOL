*>--- conformance-case
*> id: pb6298_turn_checking_refused_at_85
*> rules: [GR-8.4.3.3.4-5]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6298 - the below-edition refusal of pb6298_unchecked_abort_raises_no_condition:
      *> exception conditions and the >>TURN directive that enables checking for one begin at
      *> COBOL-2002 (cite.py: OK §2002:7.2.19 "The TURN directive is used to turn checking for
      *> specified exception conditions on or off"; COBOL-85 has no exception conditions), so at 85 there is
      *> no checking to enable and the program is refused. At 85 the reference-modification
      *> violation of that test is an undefined result with no condition (§1985:IV.4.3.8.4.4 GR4).
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298TURN85.
       PROCEDURE DIVISION.
           DISPLAY "NEVER COMPILED"
           STOP RUN.
