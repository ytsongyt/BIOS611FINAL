The Project and How it Shall Be Graded
======================================

Project 100 Points

Technical Component
===================

1. git repository (~ 5pts) - 
   not all `git add -A :/`
   .gitignore configured for your dev env
2. README.md
   brief description of the project
   instructions on how to build/run the container
   instructions on how to build the report.pdf/.html file in the repo
   instructions for "developers"
      "the whole project is organized as a Makefile..."
   instructions on where to get the data
   (alltogether ~15 pts)
3. Makefile
   phony clean target
   properly broken up into tasks with correctly tracked dependencies 
   and a `make report.pdf` or something like that. (~15pts)
4. Dockerfile
   A dockerfile that your work runs in
   M1 amoselb/rstudio-m1 
   actually installs packages you need (sum 50 pts)


git clone
docker build . -t <student-name>
docker run ....
open terminal in rstudio 
make report.pdf

how to test this for yourself:

cd /tmp
git clone <repo>
do that stuff





Datascience Component
=====================

1. fairly deep description of the data set
2. 4-6 figures reflecting questions you asked about the data set
3. 1-2 methods we talked about
4. concluding notes potential future directions

Notes: you don't a coherent analysis of a data set. You can use multiple data sets. 

