      *>--- conformance-case
      *> id: pb7780-floating-after-continued-literal
      *> rules: [SR-6.2.3.2-5, 2002-SR-6.1.2.1-5, 2014-SR-6.2.2.1-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 6.2.3.2 SR5: 'A floating literal continuation indicator shall
      *> not be specified on a line that contains a fixed literal
      *> continuation indicator.' The hyphen continues the first
      *> literal; a SECOND literal of the same line ends in the floating
      *> indicator. Each literal uses one form of continuation, so SR4
      *> is kept and SR5 alone refuses the line (kb/Work PB7780).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7780N.
       PROCEDURE DIVISION.
           DISPLAY "AB
      -    "CD" "EF"-
           "GH".
           STOP RUN.
