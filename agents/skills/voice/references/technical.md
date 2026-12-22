# Technical updates

## A difficult upgrade

Hi guys.

I've finally managed to update the database library (while the update makes
it more effective, the developer experience to make this work was something
terrible). With that, I've also updated some other dependencies including
Biome. When you pull the latest changes, please run pnpm install and then
restart IDE so that Biome extension picks up the latest version.

To properly integrate running migrations into CD, I've had to move their
execution into GitHub Actions which also forced me to restructure the whole
pipeline. It's now a little bit more organized and the resulting Docker image
is about half the size because it doesn't need to install the library to
execute migrations anymore.

Tough one, but definitely a step in the right direction.

## Moving the checks

All the CI checks (tests, lint, typecheck) are now running on self hosted
runners. Let's see if everything works as expected, then I'll move build/deploy
pipelines there too. Important point is that these checks consume the most CI
minutes so our usage should already be trimmed significantly going forward.

## A shared package

Hi guys, I've merged a commit that puts all UI components into a single
package. That means we now have to maintain a single set of UI components
resulting in a consistent UI across all our web apps. As a nice side effect,
there's a theme switcher. It's also present on admin but the light theme needs
a bit of work there.

I apologize for probably causing some conflicts in your branches that hopefully
shouldn't be hard to fix as it's just about updating the imports.

## A second use case

Along the way, I've also noticed we had the database relation definition
between the two tables on the wrong side (the general good practice is to
define the foreign key on the table that depends on the other one). So I've
changed it and started fixing the code.

However, I've soon found out that we're using the same table for something
else as well. Obviously, I've hit a bit of a roadblock because in that case,
there's no corresponding record in the other table.

To me, there are 2 separate use cases and each should have its own table.
Maybe I'm missing something so I'd like to know your input here as well.

## A slow lookup

Agreed and makes sense. Everything proposed is possible for engineers already
(log filtering in Grafana is very easy). The problem is that it becomes slow
when you're looking something up older than a few months because it's not
optimized for that.
