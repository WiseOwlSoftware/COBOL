      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-7
      *> rules: [2014-SR-14.9.4.2-7, SR-14.9.4.3-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR7 (§2023:14.9.4.3 SR7): the item of the
      *> RETURNING phrase is a data item "defined in the file,
      *> working-storage, local-storage, or linkage section". FR stands
      *> in the file section, LS in the local-storage section and LK in
      *> the linkage section. SR7R returns ret to each.
      *> Fails if an item of one of the three sections is refused, or if
      *> it does not receive the value.
       identification division.
       program-id. sr7m.
       environment division.
       input-output section.
       file-control.
           select f assign "sr7.dat".
       data division.
       file section.
       fd f.
       01 fr pic x(3).
       local-storage section.
       01 ls pic x(3).
       procedure division.
           open output f
           call "sr7r" as nested returning fr
           display fr
           close f
           call "sr7r" as nested returning ls
           display ls
           call "sr7k" as nested using ls
           stop run.
       identification division.
       program-id. sr7r common.
       data division.
       linkage section.
       01 r pic x(3).
       procedure division returning r.
           move "ret" to r
           goback.
       end program sr7r.
       identification division.
       program-id. sr7k.
       data division.
       working-storage section.
       linkage section.
       01 lk pic x(3).
       procedure division using lk.
           move "---" to lk
           call "sr7r" as nested returning lk
           display lk
           goback.
       end program sr7k.
       end program sr7m.
