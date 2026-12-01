# Taste: How Each Part Is Built

A reference decides what a change does, never how it lands in this product. Each decision is rebuilt in the product's own components, spacing, and words, and some details no screen shows at all: where a new label sits, what it says, where a displaced control goes. Left alone, those calls drift to the same habits in every product: a gradient, a pill badge, an icon beside every label, a subtitle restating the title, a card around everything. These rules replace the habits with relations read from the product in front of you.

Authority runs in this order:

1. The preserve list and the design system.
2. This file, for each part's size, rank, spacing, alignment, and wording.
3. The cited screens, for what each change does and where its parts sit.

When a cited screen and this file disagree, this file wins: a screen that makes a part big doesn't make it big here if this product's job ranks it lower. This file never starts a change. These rules are method, not evidence, and are never cited to the user.

## Dealbreakers

Fix a result that breaks one before taking screenshots, whatever a reference shows.

1. **Don't add for the sake of adding.** Every element the result gains answers a change's problem. Empty space is not a problem. Add no icon, badge, divider, shadow, background panel, or illustration that a change does not need.
2. **Don't add text the job doesn't need.** No subtitle restating a heading, no helper line under a clear control, no label on something the screen already explains. When a change needs words, write the shortest plain label in the case, tense, and tone of the copy around it.
3. **Don't add a gradient the design system doesn't have.** Use one only where a token or an existing component already does. Otherwise use the flat colour role of the nearest sibling.
4. **Don't blend directions.** A result or a variation carries only its own direction's decisions, even where another direction's screen looks better for one part.

## Rules

None of these says how anything looks; the look is the product's. They decide only relations.

1. **Change the least that answers the problem.** Rearrange before you restyle. A part no change needs keeps its position, size, and treatment.
2. **A new element copies its nearest sibling:** the component, size, weight, colour role, and spacing of the closest element doing the same kind of job. Nothing gets a treatment the screen doesn't already use.
3. **One thing leads.** A new or changed part sits at or below the rank of what it serves and never outranks the job's first step, whatever rank it has on a cited screen.
4. **Things sit beside what they are about.** A label goes on the side of its subject the product already uses. The gap inside a group is smaller than the gap between groups.
5. **Use the lines already there.** A new element aligns to an existing edge and sits on an existing spacing step.
6. **The same thing looks the same.** Two elements doing one job in the target get one treatment.
7. **The platform's positions hold.** Primary action, back, close, and dismiss go where the platform puts them, as the product already does.

## Reading the result

Check the dealbreakers first, then compare each added or changed part with its sibling. If a reader could tell which part was added by how it looks, rule 2 was broken. If the part draws the eye before the thing it serves, rule 3 was.
