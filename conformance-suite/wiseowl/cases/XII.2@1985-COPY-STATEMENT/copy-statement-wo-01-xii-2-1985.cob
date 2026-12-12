      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5473-copy-unqualified-text-name
      *> rules: [1985-SR-XII.2.3-1]
      *> files: [PB5473TX.cpy, PB5473LA/PB5473TX.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR1 (cite.py --check: OK): "If more than one COBOL
      *> library is available during compilation, text-name-1 must be
      *> qualified by library-name-1". The second COPY makes the library
      *> PB5473LA available beside the default library, so the first COPY,
      *> which names no library, is refused at 85 (COBOL0900, the
      *> introduction gate of the 2002 relaxation, constructs row
      *> copy-unqualified-text-name-2002; kb/Work PB5473) - although it is
      *> written before the COPY that names the second library. 2002 takes
      *> the unqualified text from the default library (§2002:7.1.2.3 GR3).
      *> The accepted twin is pb5473-copy-every-text-qualified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5473U.
       PROCEDURE DIVISION.
       P1.
           COPY PB5473TX.
           COPY PB5473TX OF PB5473LA.
           STOP RUN.
      *>--- test
      *> id: pb5473-copy-every-text-qualified
      *> rules: [1985-SR-XII.2.3-1, 1985-GR-IV.4.2.2.1.1-9, 1985-SR-IV.4.3.8.1-L2.7]
      *> accept: [85]
      *> files: [PB5473TX.cpy, PB5473LA/PB5473TX.cpy, PB5473LB/PB5473TY.cpy]
      *> portable: unverified
      *>---
      *> §1985:XII.2.3 SR1 (cite.py --check: OK): "If more than one COBOL
      *> library is available during compilation, text-name-1 must be
      *> qualified by library-name-1 identifying the COBOL library in which
      *> the text associated with text-name-1 resides." The libraries
      *> available are the default library and each library a COPY
      *> statement names with OF or IN that a library place holds (the
      *> DOC-A.1-40 determination, kb/Work PB5473): PB5473LA and PB5473LB
      *> here, so each COPY qualifies its text-name and the program is
      *> legal at 85. The text the default library holds under the same
      *> name (PB5473TX.cpy, DEFAULT) is not taken. Expected: LIBRARY A,
      *> LIBRARY B. The refused twin is pb5473-copy-unqualified-text-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5473Q.
       PROCEDURE DIVISION.
       P1.
           COPY PB5473TX OF PB5473LA.
           COPY PB5473TY IN PB5473LB.
           EXIT PROGRAM.
       END PROGRAM PB5473Q.
