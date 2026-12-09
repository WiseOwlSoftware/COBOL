# PB6578 - folded into the landing driver (2026-11-30)

The owner's next instruction ("Each path to main should run sequentially, not wait indefinate time for some random other
process to detect its waiting and pick it up") makes the findings finisher one step of a sequential driver, not a new
review-lane rule: kb/Work PB6579 (the decision) and PB6580 (the driver, which flips this note landed). Build PB6580, not a
separate review-lane change.
