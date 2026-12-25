      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-1
      *> rules: [2014-SR-14.9.4.2-1, SR-14.9.4.3-1, 2014-GR-14.9.4.3-3,
      *>    GR-14.9.4.4-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR1 (§2023:14.9.4.3 SR1): identifier-1 of a CALL
      *> statement "shall be defined as an alphanumeric, national, or
      *> program-pointer data item". NN is a national data item and NG a
      *> national group. Each has the value SR1S, the name of the
      *> contained program, and the program is identified by "the
      *> content of the data item referenced by identifier-1"
      *> (§2014:14.9.4.3 GR3b, §2023:14.9.4.4 GR3b).
      *> Fails if a national item is refused, or if its characters are
      *> not taken as the name: no program is found and a line is
      *> missing.
       identification division.
       program-id. sr1m.
       data division.
       working-storage section.
       01 nn pic n(4) value n"SR1S".
       01 ng group-usage national.
          05 ng1 pic n(4) value n"SR1S".
       procedure division.
           call nn
           call ng
           stop run.
       identification division.
       program-id. SR1S common.
       procedure division.
           display "called"
           goback.
       end program SR1S.
       end program sr1m.
