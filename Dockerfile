FROM --platform=linux/amd64 rocker/verse@sha256:fb8502de38a020654a82a8ace4c66da5068801baba39ae6560921df655b36d46
USER root
ENV RENV_CONFIG_CACHE_ENABLED=FALSE
COPY renv.lock /tmp/project-renv.lock
RUN Rscript --vanilla -e "renv::restore(project='/tmp/restore', lockfile='/tmp/project-renv.lock', library='/usr/local/lib/R/site-library', prompt=FALSE)"
WORKDIR /project
COPY . /project
CMD ["make", "report.pdf"]
