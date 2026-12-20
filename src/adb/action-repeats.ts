/** Counts how many entries at the end of `window` equal `key`: the length of the newest run of `key`. */
export function trailingRepeats(window: string[], key: string): number {
  //@ ensures \result >= 0 && \result <= window.length
  //@ ensures forall(i: nat, i < window.length && i + \result >= window.length ==> window[i] === key)
  //@ ensures forall(i: nat, i < window.length && i + \result + 1 === window.length ==> window[i] !== key)
  //@ type start nat
  let start = window.length;
  while (start > 0 && window[start - 1] === key) {
    //@ invariant start <= window.length
    //@ invariant forall(i: nat, i < window.length && i >= start ==> window[i] === key)
    //@ decreases start
    start = start - 1;
  }
  return window.length - start;
}
