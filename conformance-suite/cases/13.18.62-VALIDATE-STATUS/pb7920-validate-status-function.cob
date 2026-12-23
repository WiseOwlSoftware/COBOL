      *>--- conformance-case
      *> id: pb7920-validate-status-function
      *> rules: [SR-13.18.62.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.62.3 SR1 (§2002:13.16.60.2 SR1): "Literal-1
      *> or the data item referenced by identifier-1 shall be valid
      *> as a sending operand for a MOVE statement specifying the
      *> subject of the entry as the receiving operand." V is not
      *> numeric, so its CLASS clause fails and S receives the value
      *> the clause names, the upper case of "bad".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920VS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(2) CLASS IS NUMERIC.
       01  S PIC X(3) VALUE "ok "
           VALIDATE-STATUS IS FUNCTION UPPER-CASE("bad")
               WHEN ERROR FOR V.
       PROCEDURE DIVISION.
           MOVE "zz" TO V
           VALIDATE V
           DISPLAY "S=" S
           STOP RUN.
