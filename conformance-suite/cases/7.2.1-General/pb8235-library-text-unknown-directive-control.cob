      *>--- conformance-case
      *> id: pb8235-library-text-unknown-directive-control
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> files: [PB8235K.cpy]
      *> source-format: fixed
      *>---
      *> The control of pb8235-library-text-unknown-directive: the line
      *> in the false path of the library text is a correct directive,
      *> which is omitted with the path.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235GK.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COPY PB8235K.
           DISPLAY "OK".
           STOP RUN.
