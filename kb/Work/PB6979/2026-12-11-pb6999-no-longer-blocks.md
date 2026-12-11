# PB6979: PB6999 no longer blocks it (2026-12-11, wave 20262463 group A)

PB6999 landed its second half: the record-area channel's sending image (`RecordAreaImage.Of`) has its node twin, `RecordAreaImage.TryNode`. This note called
no record-area primitive; what it still needs is the tree twin of the general place writes its member calls (`PlaceRenderer.WriteVarGroupImage` and `Write` in
`ActivatedFormalEmitter`), which is a `PlaceTree` form, not a store primitive. `blocked_by` drops PB6999: the conversion builds the twin it needs in its own change
(`PlaceTree.TryWrite` is `Write`'s twin already).
