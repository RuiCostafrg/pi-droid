import «action-repeats.def»

set_option velvet.semantics.termination "total"

prove_correct trailingRepeats by
  velvet_vcgen [trailingRepeats] with finish
