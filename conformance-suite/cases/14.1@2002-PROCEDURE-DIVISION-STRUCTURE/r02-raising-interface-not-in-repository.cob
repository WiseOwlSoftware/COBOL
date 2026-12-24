      *>--- conformance-case
      *> id: r02-raising-interface-not-in-repository
      *> rules: [2002-SR-14.1.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR9: "Interface-name-1 shall be the name of an
      *> interface specified in the REPOSITORY paragraph."
      *> The RAISING phrase names OWN02IFC, which no REPOSITORY
      *> paragraph specifies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02RI.
       PROCEDURE DIVISION RAISING OWN02IFC.
       M.
           STOP RUN.
