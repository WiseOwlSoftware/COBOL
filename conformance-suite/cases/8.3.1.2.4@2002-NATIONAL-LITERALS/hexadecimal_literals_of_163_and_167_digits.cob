      *>--- conformance-case
      *> id: hexadecimal_literals_of_163_and_167_digits
      *> rules: [2002-SR-8.3.1.2.4.2-5]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.2 SR5: the digits of a hexadecimal
      *> national literal come in groups, whose length is the
      *> implementor's. 163 and 167 are prime numbers, so no length
      *> of two or more divides both, and one of the literals has a
      *> group that is not complete. With one digit for a character
      *> both have more than the 160 characters of SR1. The program
      *> is illegal whatever the length is; an implementation that
      *> fills up or drops the last group accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXODD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MARK PIC X VALUE "A".
       01  A PIC N(160) VALUE
           NX"004004100410041004100410041004100410041004100410"-
           "041004100410041004100410041004100410041004100410"-
           "041004100410041004100410041004100410041004100410"-
           "0410041004100410041".
       01  B PIC N(160) VALUE
           NX"004100400410041004100410041004100410041004100410"-
           "041004100410041004100410041004100410041004100410"-
           "041004100410041004100410041004100410041004100410"-
           "04100410041004100410041".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY MARK
           STOP RUN.
