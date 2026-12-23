      *>--- conformance-case
      *> id: FMT-12_3_8_2
      *> rules: [FMT-12.3.8.2, SR-8.10-T2.14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.2 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.2.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPO1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE REVERSE INTRINSIC.
       PROCEDURE DIVISION.
           DISPLAY UPPER-CASE("abc")
           DISPLAY REVERSE("xyz")
           STOP RUN.
