      *>--- conformance-case
      *> id: pb6587-prototype-below-2002
      *> rules: [FMT-11.10.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6587 - PROGRAM-ID ... IS PROTOTYPE (the second
      *>   general format of the PROGRAM-ID paragraph) is a 2002
      *>   construct. At --std 85 the edition gate refuses it
      *>   (COBOL0900) and that is the ONE verdict: the prototype body
      *>   screen (COBOL2272) and the source-unit shape screen
      *>   (COBOL2274, which cites the 1985 END PROGRAM header rule)
      *>   are not asked of a unit kind the edition does not have.
      *>   The one-verdict half is asserted by
      *>   PrototypeUnitRulesTests.PrototypeBelowItsIntroduction_DrawsTheGateAlone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6587PR IS PROTOTYPE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAN".
           STOP RUN.
