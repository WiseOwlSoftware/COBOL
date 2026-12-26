      *>--- conformance-case
      *> id: alphanumeric_argument_by_reference_beside_a_value_one
      *> rules: [2002-SR-8.4.2.2.2-8, 2014-SR-8.4.2.2.2-10,
      *>    SR-8.4.3.2.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR10 (§2014:8.4.2.2.2 SR10, §2002:8.4.2.2.2
      *> SR8): if "the formal parameter corresponding to argument-1
      *> is specified with a BY VALUE phrase", argument-1 shall be of
      *> class numeric, object, or pointer. The first formal
      *> parameter has the BY REFERENCE phrase, so the rule does not
      *> bind its argument X2, which is alphanumeric; the second has
      *> the BY VALUE phrase, and its argument N2 is numeric. The
      *> function strings AB and 41 together. Fails if every argument
      *> of a function with a BY VALUE parameter must be of these
      *> classes.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ARBVF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(2).
       01 N PIC 9(2).
       01 R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE A BY VALUE N
           RETURNING R.
       P1.
           MOVE SPACES TO R
           STRING A N DELIMITED BY SIZE INTO R
           GOBACK.
       END FUNCTION ARBVF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARBVM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ARBVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X2 PIC X(2) VALUE "AB".
       01 N2 PIC 9(2) VALUE 41.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION ARBVF (X2 N2) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM ARBVM.
