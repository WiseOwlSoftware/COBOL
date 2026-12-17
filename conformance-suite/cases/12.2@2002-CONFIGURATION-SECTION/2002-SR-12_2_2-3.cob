      *>--- conformance-case
      *> id: 2002-SR-12_2_2-3
      *> rules: [2002-SR-12.2.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR3 (Configuration section). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2644 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. TESTCLS.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. MYPC.
       END FACTORY.
       END CLASS TESTCLS.
