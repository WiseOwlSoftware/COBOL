      *>--- conformance-case
      *> id: SR-12_3_3-2
      *> rules: [SR-12.3.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.3 SR2 (Configuration section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.3.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: Configuration section in the class
      *> definition (not the method) is the legal form. Computer-name is
      *> a system-name whose formation the implementor may restrict
      *> (8.3.2.3.1), so drop MYCOMP. (§2023:12.3.3 SR2)
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAYHI.
       PROCEDURE DIVISION.
           DISPLAY "HI FROM METHOD".
       END METHOD SAYHI.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SAYHI"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
