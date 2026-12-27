---
layout: documentation
---
# Module Documentation Publishing

The public documentation under `/docs/<Module>/` describes the module version users can install from the PowerShell Gallery.

## Release-aligned documentation

The website does not store the documentation of active modules.
Each build runs `.github/scripts/fetch-modules.sh`, which clones every active module at its latest GitHub release into `modules/`.
Drafts and prereleases are skipped, so the pages match the package users get from `Install-Module`.
The pages of archived modules are copies in `pages/`, because their repositories can no longer change.

The Pages workflow builds and deploys the site on every push to `master`, on a daily schedule, and on manual dispatch.
A module release appears on the website with the next deployment.
To publish it sooner, run the "Deploy Jekyll to Pages" workflow on `master` by hand.

## Changing module documentation

Change the documentation in the module repository.
It reaches the website with the module's next release.

Documentation that describes unreleased behavior must not appear under `/docs/<Module>/`.
If it is useful before a release, publish it under a clearly labeled preview location that says it may not match the latest PowerShell Gallery package.

## Listing the commands of a module

The page `/docs/<Module>/commands/` does not need a handwritten list of commands.
This line in its Markdown source adds a table of all command pages below that address:

```liquid
{% raw %}{% include commandIndex.html prefix="Confluence" %}{% endraw %}
```

`prefix` is the module's `DefaultCommandPrefix`.
Leave it out if the module has none.

## Building locally

Run the fetch script before you build or serve the site:

```bash
bash .github/scripts/fetch-modules.sh &&
    bundle exec jekyll build --baseurl ""
```

The development container runs the script when it is created.
Run it again to pick up a newer module release.
