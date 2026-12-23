*>--- conformance-case
*> id: pb8074-external-file-one-name-two-sequences
*> rules: [GR-12.4.5.3-1, 2002-GR-12.3.4.3-1, 2014-GR-12.4.4.3-1]
*> source-format: free
*>---
*> §2023:12.4.5.3 GR1 g) (§2002:12.3.4.3 GR1, §2014:12.4.4.3 GR1): "The same specification of COLLATING SEQUENCE clauses." An
*> alphabet-name is its own source element's word: AA is STANDARD-1 in the first program and EBCDIC in the second, so the two entries of
*> one external file connector give two sequences. Refused; a compiler that compares the names accepts it.
identification division.
program-id. FXC25A.
environment division.
configuration section.
special-names.
    alphabet aa is standard-1.
input-output section.
file-control.
    select f assign "gr1g" indexed record k collating sequence is aa.
data division.
file section.
fd f external.
01 r.
   02 k pic x(2).
procedure division.
    call "FXC25B"
    stop run.
end program FXC25A.
identification division.
program-id. FXC25B.
environment division.
configuration section.
special-names.
    alphabet aa is ebcdic.
input-output section.
file-control.
    select f assign "gr1g" indexed record k collating sequence is aa.
data division.
file section.
fd f external.
01 r.
   02 k pic x(2).
procedure division.
    goback.
end program FXC25B.
