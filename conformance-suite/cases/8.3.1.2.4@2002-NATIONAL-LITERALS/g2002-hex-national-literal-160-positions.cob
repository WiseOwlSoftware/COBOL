      *>--- conformance-case
      *> id: g2002-hex-national-literal-160-positions
      *> rules: [2002-SR-8.3.1.2.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.2 SR1, under ALL FORMATS: "The length of a
      *> national literal, excluding the separators that delimit the
      *> literal, shall be greater than zero and less than or equal to
      *> 160 national character positions." SR5 leaves to the
      *> implementor how many hexadecimal digits are one position; the
      *> program takes four, the digits of a UTF-16 code unit.
      *> The control of g2002-hex-national-literal-161-positions and of
      *> g2002-hex-national-literal-zero-length: 640 digits, 160
      *> positions, moved to an item of 161, whose last position is a
      *> space.
      *> Fails if the digits of the source text are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT06-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE NX"004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041004100410041004100410041"-
           "00410041004100410041004100410041"
               TO N1
           IF N1 (160:1) = NX"0041" AND N1 (161:1) = SPACE
               DISPLAY "160 POSITIONS"
           END-IF
           STOP RUN.
