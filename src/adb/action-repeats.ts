/** Counts how many entries at the end of `actions` equal `key`: the length of the newest run of `key`. */
export function trailingRepeats(actions: string[], key: string): number {
  //@ ensures \result >= 0 && \result <= actions.length
  //@ ensures forall(i: nat, i < actions.length && i + \result >= actions.length ==> actions[i] === key)
  //@ ensures forall(i: nat, i < actions.length && i + \result + 1 === actions.length ==> actions[i] !== key)
  //@ type start nat
  let start = actions.length;
  while (start > 0 && actions[start - 1] === key) {
    //@ invariant start <= actions.length
    //@ invariant forall(i: nat, i < actions.length && i >= start ==> actions[i] === key)
    //@ decreases start
    start = start - 1;
  }
  return actions.length - start;
}
