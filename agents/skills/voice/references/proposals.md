# Proposals and trade-offs

## Trying a library

When I was setting up the better docs UI yesterday (it's using Scalar, btw),
I noticed in their docs a mention about express-zod-api package. It can
supposedly generate OpenAPI docs from endpoint definitions which would be
great because we wouldn't need those tedious comments on every REST endpoint.
And since we're already using zod for validation, it could play nicely with
our API.

My biggest concern is the popularity of the package, seems pretty new. Has
anyone used it before?

## Switching gradually

I absolutely agree that it makes the most sense to switch the API first
instead of adding more endpoints. How long it's going to take is a good
question. There aren't that many endpoints, the most difficult would be the
ones used by older clients, because those must work 1:1 as we can't expect
all clients to be updated at once.

Of course, we can't just spend 2 months rewriting everything. So my thinking
is not adding more stuff that would be harder to switch in the future and do
the switch gradually.

## Where to run a script

My idea was to run the script directly in GitHub Actions, i.e. manual trigger
where we pass in env vars and script inputs. Not sure if that's feasible,
though. Maybe another way is to build a dedicated script Docker image which
GitHub Actions triggers, Docker container spins up, runs the script and shuts
down.

## A preference, with reservations

I don't have anything against Svelte and I'd be happy to use it (although I
have more experience with React) as long as it's SPA. Depends on the rest of
the team.

## A simpler setup

The setup of having a single API that apps consume is much simpler to manage,
maintain and it can go a long way.

I'm proposing to try to gradually get there by not writing any new server
side code in the apps but rather rely on the API. Of course, if you don't
agree with this approach, we don't have to go this way. I just think it would
make our lives much easier and we wouldn't get locked in a very opinionated
framework.
