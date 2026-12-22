\version "2.24.4"
\header {

    author = "Artur J. Dobija"
    subject = "My LilyPond project."
    keywords = #'(lilypond)
    creationDate = "Tue Dec 22 15:21:31+0100 2026"

    %
    %   A (unique) name of the package.
    %
    lypm-name = "ly-testing"

    %
    %   A version of the package.
    %   * INCREMENT TO PUBLISH *
    %
    lypm-version = "0.0.3"

    %{

        1) I'm on "develop" branch.
        2) I run "lilypond main.ly"
        3) package.ily updates.
        4) if version has changed... attempt to publish!
        ________________________________________________

        * PREPARE *:

        1) Run tests — TO DO !!!

        1) Assert that:

        —   1) git exists
               [ IF NOT -> throw. ]

        —   2) all changes have been commited
               [ IF NOT -> throw. ]

                `git diff --cached`

        –   3) tag for this version does not yet exist
               [ IF NOT -> throw ]

        2) Create tag

            `git tag VERSION -a`

        * PUBLISH *:

        3) remote exists
           [ IF NOT -> inform that no remote repo is set. ]

            `git remote -v`

        4) remote responds
           [ IF NOT -> throw ]

            `git ls-remote`

        PUBLISH - tag:

        1) Tag current commit.

            `git tag VERSION -a`

        1) Push to repo WITH tags

            `git push`

        3) Push to repo WITH tags.

            `git push && git push origin tag VERSION`



    % %}

    %
    %   A short description of the project.
    %
    lypm-description = "My awesome project."

    %
    %   Type of the project.
    %   ! can be: 'module' or 'project' !
    %
    lypm-type = "module"

    %
    %   The main remote repository where this project is hosted.
    %   NOTE: currently, only git-based remote repos are supported.
    %
    lypm-repository = "https://github.com/Early-Music-Typesetting/ly-testing.git"

    %
    %  A URL (or other contact) where bugs or issues can be reported.
    %
    lypm-bugs = ""

    %
    %   A URL to the project's homepage.
    %   Example: "https://github.com/early/example#readme"
    %
    lypm-homepage = ""

    %
    %  URL with details for funding.
    %
    lypm-funding = ""

    %
    %  How to contact the developer (e.g. via email).
    %
    lypm-contact = "chanted.studio@arturdobija.com"

}
