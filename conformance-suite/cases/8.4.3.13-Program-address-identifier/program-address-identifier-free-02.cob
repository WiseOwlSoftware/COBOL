*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1c23-program-address-boolean-literal
*> rules: [SR-8.4.3.13.3-2]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.13.3 SR2 — literal-1 of ADDRESS OF PROGRAM shall be alphanumeric or national
      *> Rule: "Literal-1 shall be an alphanumeric or national literal whose length is not zero."
      *>   cite.py: OK  §2023:8.4.3.13.3 SR2  (Syntax rules)
      *> B"1" is a boolean literal of length 1 (boolean literals exist from COBOL 2002): legal as a
      *> literal, non-zero length, but neither alphanumeric nor national, so only this rule rejects it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM B"1"
           STOP RUN.
       END PROGRAM L1C23F.
*>--- test
*> id: l1c23-program-address-zero-length-literal
*> rules: [SR-8.4.3.13.3-2]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.13.3 SR2 — literal-1 of ADDRESS OF PROGRAM shall not be of zero length
      *> Rule: "Literal-1 shall be an alphanumeric or national literal whose length is not zero."
      *>   cite.py: OK  §2023:8.4.3.13.3 SR2  (Syntax rules)
      *> "" is a zero-length alphanumeric literal (§2023:8.3.3.1: "If the opening and closing delimiters are
      *> contiguous, the length of the literal is zero"; cite.py: OK  §2023:8.3.3.1).  It is alphanumeric, so
      *> only the length half of SR2 rejects it.  The category half is the sibling negative
      *> l1c23-program-address-boolean-literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM ""
           STOP RUN.
       END PROGRAM L1C23E.
*>--- test
*> id: l1c23-program-address-prototype-not-in-repository
*> rules: [SR-8.4.3.13.3-3]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.13.3 SR3 — program-prototype-name-1 must be specified in the REPOSITORY paragraph
      *> Rule: "Program-prototype-name-1 shall be a program prototype specified in the REPOSITORY
      *>   paragraph."   cite.py: OK  §2023:8.4.3.13.3 SR3  (Syntax rules)
      *> L1C23G has no REPOSITORY paragraph.  L1C23H is a real outermost program of the same
      *> compilation unit, so the bare word is a program-name, but it is not a program prototype
      *> specified in the REPOSITORY paragraph (SR3), and it is not a data item either (so the
      *> identifier-1 arm cannot take it).  The same word WITH the REPOSITORY entry is the positive
      *> arm 4 of conformance:cases/8.4.3.13-Program-address-identifier/pb549_program_address_identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM L1C23H
           STOP RUN.
       END PROGRAM L1C23G.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23H.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM L1C23H.
*>--- test
*> id: pb1551-program-address-move
*> rules: [SR-8.4.3.13.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1551 - ISO 8.4.3.13.3 SR4: "This identifier format shall not
      *> be specified as a receiving operand." (cite.py: OK 8.4.3.13.3 4))
      *> A program-address-identifier as MOVE's receiving operand. MOVE of a
      *> pointer is also 14.9.25.3 SR1's (COBOL0809, for the sender); the
      *> receiver is refused by SR4 (COBOL3979), no longer by 8.9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551PA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM "PB1551PA"
           MOVE PP TO ADDRESS OF PROGRAM "PB1551PA"
           STOP RUN.
       END PROGRAM PB1551PA.
