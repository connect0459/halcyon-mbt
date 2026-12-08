///|
/// A processor that runs several in order, each on the output of the one
/// before.
pub struct Compose {
  priv steps : Array[&ImageProcessor]
}

///|
/// A processor running `steps` first to last; later changes to the array do not
/// affect it.
pub fn Compose::new(steps : Array[&ImageProcessor]) -> Compose {
  { steps: steps.copy(), }
}

///|
/// The steps' identifiers joined by `|`, so that order is part of the identity.
pub impl ImageProcessor for Compose with fn identifier(self) {
  self.steps.map(step => step.identifier()).join("|")
}

///|
/// Run each step in order, stopping at the first that raises.
pub impl ImageProcessor for Compose with fn process(self, source) {
  let mut current = source
  for step in self.steps {
    current = step.process(current)
  }
  current
}
