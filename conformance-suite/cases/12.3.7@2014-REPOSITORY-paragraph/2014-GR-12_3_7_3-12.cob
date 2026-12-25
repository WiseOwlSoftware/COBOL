      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-12
      *> rules: [2014-GR-12.3.7.3-12, 2002-GR-12.2.7.3-12,
      *>    GR-12.3.8.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.3 GR12 (§2002:12.2.7.3 GR12 and §2023:12.3.8.4
      *> GR12 the same): "Within the scope of the containing environment
      *> division, a reference to function-prototype-name-1 is a
      *> reference to a user-defined function, and not to an intrinsic
      *> function of the same name."
      *> INNER3 is contained in PMAIN7, whose paragraph names REVERSE,
      *> so its reference activates the function of this group: XYZ.
      *> SIBLING is a separate program outside the scope, and its
      *> reference is to the intrinsic function: CBA.
      *> Fails if the user-defined function is not known in the
      *> contained program, or hides the intrinsic one in the whole
      *> compilation group.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. REVERSE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 R PIC X(3).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE "XYZ" TO R.
       END FUNCTION REVERSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE.
       PROCEDURE DIVISION.
           CALL "INNER3" CALL "SIBLING"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION REVERSE(W)
           GOBACK.
       END PROGRAM INNER3.
       END PROGRAM PMAIN7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBLING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION REVERSE(W)
           GOBACK.
       END PROGRAM SIBLING.
