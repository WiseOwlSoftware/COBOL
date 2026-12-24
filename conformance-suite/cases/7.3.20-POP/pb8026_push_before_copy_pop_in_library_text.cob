      *>--- conformance-case
      *> id: pb8026_push_before_copy_pop_in_library_text
      *> rules: [GR-7.3.4-3, GR-7.3.20.4-1]
      *> accept: {from: 2023}
      *> files: [PB8026Q.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR1: "If directive-name is specified and there was
      *> a previously executed PUSH directive that stored the state of the
      *> directive referenced by directive-name and that stored directive
      *> was not removed by a POP directive, the state of the compiler
      *> directive referenced by the POP directive shall be restored." The
      *> library text begins in free form, the format in effect for the COPY
      *> statement (§2023:7.3.24.3 GR3), and its POP restores the fixed form
      *> the PUSH before the COPY statement saved. A SOURCE FORMAT directive
      *> follows the COPY statement, so nothing rests on the format there.
      *> Fails if the POP in library text restores nothing (the comment
      *> line of the library text is read in free form) or the library
      *> text does not begin in free form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8026B.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>PUSH SOURCE
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE".
COPY PB8026Q.
       >>SOURCE FORMAT IS FIXED
000100     DISPLAY "FIXED"
           STOP RUN.
