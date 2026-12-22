      *>--- conformance-case
      *> id: SR-12_3_8_3-1
      *> rules: [SR-12.3.8.3-1, GR-12.3.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.3 SR1 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPDUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE INTRINSIC
           FUNCTION REVERSE INTRINSIC
           FUNCTION UPPER-CASE INTRINSIC.
       PROCEDURE DIVISION.
           DISPLAY UPPER-CASE("abc")
           DISPLAY REVERSE("abc")
           DISPLAY UPPER-CASE(REVERSE("xyz"))
           STOP RUN.
