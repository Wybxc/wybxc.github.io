// Typst exports layout through CSS. MathJax needs MathML attributes
// because it computes its own layout instead of using the native table CSS.
(() => {
  // MathML has no calligraphic mathvariant. Convert Typst's variation selector
  // to MathJax's internal TeX variant before the MathML input is compiled.
  document.querySelectorAll('math mi').forEach(identifier => {
    if (identifier.textContent?.includes('\uFE00')) {
      identifier.textContent = identifier.textContent
        .replace(/\uFE00/g, '')
        .normalize('NFKC');
      identifier.setAttribute('data-mjx-variant', '-tex-calligraphic');
      // identifier.setAttribute('mathvariant', 'script');
    }
  });

  // MathJax defaults table cells to text style, even inside display math.
  // Typst overrides that through CSS for multiline equations. Transfer the
  // computed cell style so inline()/display(), scripts, and nested contexts
  // retain their intended style; ordinary matrices are deliberately excluded.
  document.querySelectorAll('math mtable.multiline-equation').forEach(table => {
    if (table.hasAttribute('displaystyle')) return;
    const cell = table.querySelector(':scope > mtr > mtd');
    if (!cell) return;
    const style = getComputedStyle(cell).getPropertyValue('math-style');
    if (style === 'normal' || style === 'compact') {
      table.setAttribute('displaystyle', String(style === 'normal'));
    }
  });
  document.querySelectorAll('math mtable').forEach(table => {
    if (table.hasAttribute('columnalign')) return;
    const classes = table.classList;
    if (classes.contains('aligned')) {
      const columns = Math.max(0, ...Array.from(table.children, row =>
        Array.from(row.children).filter(cell => cell.localName === 'mtd').length));
      if (columns) table.setAttribute('columnalign', Array.from(
        { length: columns }, (_, index) => index % 2 ? 'left' : 'right'
      ).join(' '));
    } else if (classes.contains('cases') || classes.contains('left-align')) {
      table.setAttribute('columnalign', 'left');
    } else if (classes.contains('right-align')) {
      table.setAttribute('columnalign', 'right');
    }
  });
  document.querySelectorAll('math mtd.left-align, math mtd.right-align').forEach(cell => {
    if (!cell.hasAttribute('columnalign')) {
      cell.setAttribute('columnalign', cell.classList.contains('right-align') ? 'right' : 'left');
    }
  });

  // Typst emits zero left spacing for prefix operators. That is correct for
  // ordinary prefix use, but it also removes the relation gap when any such
  // operator follows an equals sign (for example `∏`, `lim`, or `colim`).
  // MathJax preserves the explicit zero, so restore the standard
  // relation-to-operator gap generically rather than maintaining an operator
  // name list.
  document.querySelectorAll('math mo[form="prefix"]').forEach(operator => {
    let container = operator;
    // Operators with limits or scripts are the base of a wrapper, so the
    // relation precedes that wrapper rather than the mo itself.
    const wrappers = new Set(['munder', 'mover', 'munderover', 'msub', 'msup', 'msubsup']);
    while (container.parentElement && wrappers.has(container.parentElement.localName)) {
      container = container.parentElement;
    }
    const previous = container.previousElementSibling;
    if (previous?.localName !== 'mo') return;
    // Relation/binary operators either carry an explicit infix form or an
    // explicit right spacing in Typst's MathML. Keep punctuation and fences
    // out of this rule.
    const isInfix = previous.getAttribute('form') === 'infix';
    const hasRightSpacing = previous.hasAttribute('rspace') &&
      previous.getAttribute('rspace') !== '0' &&
      previous.getAttribute('rspace') !== '0em';
    const isRelation = /^[=≅≃≈≡≠<>≤≥∈∉⊂⊆⊃⊇∼∽∝↔⇔]$/.test(
      previous.textContent?.trim() ?? '',
    );
    if (!isInfix && !hasRightSpacing && !isRelation) return;
    operator.setAttribute('lspace', '0.2777777777777778em');
  });
})();
