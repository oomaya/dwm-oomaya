/**
 * Author: Fernando C.V.
 * http://lists.suckless.org/dev/1104/7590.html
 */

/** Function to shift the current view to the left/right
 *
 * @param: "arg->i" stores the number of tags to shift right (positive value)
 *          or left (negative value)
 */
void
shiftview(const Arg *arg) {
  Arg shifted;
  int n = (int)LENGTH(tags);
  int s;

  if (!arg || !selmon || n <= 0)
    return;
  s = arg->i % n;
  if (s == 0)
    return;

  if (s > 0) /* left circular shift */
    shifted.ui = (selmon->tagset[selmon->seltags] << (unsigned int)s)
      | (selmon->tagset[selmon->seltags] >> (unsigned int)(n - s));
  else /* right circular shift */
    shifted.ui = (selmon->tagset[selmon->seltags] >> (unsigned int)(-s))
      | (selmon->tagset[selmon->seltags] << (unsigned int)(n + s));

  view(&shifted);
}
