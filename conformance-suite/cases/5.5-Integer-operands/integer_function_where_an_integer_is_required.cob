      *>--- conformance-case
      *> id: integer_function_where_an_integer_is_required
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 b) 1 (§2014:5.5, §2002:5.4): an identifier that a
      *> syntax rule requires to be an integer may reference "an integer
      *> intrinsic function". §2023:14.9.17.3 SR1 (§2014:14.9.16.2,
      *> §2002:14.8.16.2) requires it of the DEPENDING phrase of GO TO.
      *> FUNCTION INTEGER is an integer function; INTEGER (2.5) is 2, so
      *> control goes to the second procedure.
      *> A compiler that takes data items alone refuses the GO TO; one
      *> that loses the value falls through to NONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTFUNC.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P-ONE P-TWO P-THREE
               DEPENDING ON FUNCTION INTEGER (2.5).
           DISPLAY "NONE".
           STOP RUN.
       P-ONE.
           DISPLAY "ONE".
           STOP RUN.
       P-TWO.
           DISPLAY "TWO".
           STOP RUN.
       P-THREE.
           DISPLAY "THREE".
           STOP RUN.
