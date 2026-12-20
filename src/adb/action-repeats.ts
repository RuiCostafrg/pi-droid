/** Counts how many entries at the end of `actions` equal `key`: the length of the newest run of `key`. */
export function trailingRepeats(actions: string[], key: string): number {
  //@ ensures \result >= 0 && \result <= actions.length
  //@ ensures forall(j: nat, j < actions.length && j + \result >= actions.length ==> actions[j] === key)
  //@ ensures forall(j: nat, j < actions.length && j + \result + 1 === actions.length ==> actions[j] !== key)
  //@ type i nat
  //@ type run nat
  let run = 0;
  let i = 0;
  while (i < actions.length) {
    //@ invariant i <= actions.length && run <= i
    //@ invariant forall(j: nat, j < i && j + run >= i ==> actions[j] === key)
    //@ invariant forall(j: nat, j < i && j + run + 1 === i ==> actions[j] !== key)
    //@ decreases actions.length - i
    if (actions[i] === key) {
      run = run + 1;
    } else {
      run = 0;
    }
    i = i + 1;
  }
  return run;
}
