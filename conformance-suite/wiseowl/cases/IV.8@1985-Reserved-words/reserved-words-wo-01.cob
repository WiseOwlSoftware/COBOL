      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6712-address-unreserved-receiver
      *> rules: [1985-GR-IV.8-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB6712. ADDRESS is no word of COBOL-85's list of reserved words
      *> (§1985:IV.8), so at --std 85 ADDRESS OF A names no predefined identifier:
      *> it is an undeclared user word (COBOL1639). The test: that diagnostic cites
      *> the 1985 list and no §2023 clause, which EditionCitationNetDriftTests asks
      *> of this id.
      *>   cite.py --check §1985:IV.8 "The following is a list of COBOL reserved words
      *>     for the seven required modules and the five optional modules"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6712AD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A TO ADDRESS OF A.
           STOP RUN.
