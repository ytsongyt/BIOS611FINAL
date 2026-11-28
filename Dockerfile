FROM --platform=linux/amd64 rocker/verse@sha256:fb8502de38a020654a82a8ace4c66da5068801baba39ae6560921df655b36d46
USER root
RUN tlmgr option repository https://mirror.ctan.org/systems/texlive/tlnet \
    && tlmgr update --self \
    && tlmgr install amsfonts amsmath unicode-math lm fontspec geometry hyperref xcolor graphics tools booktabs float fancyvrb fvextra upquote microtype bookmark xurl footnotehyper parskip selnolig
ENV RENV_CONFIG_CACHE_ENABLED=FALSE
COPY renv.lock /tmp/project-renv.lock
RUN Rscript --vanilla -e "renv::restore(project='/tmp/restore', lockfile='/tmp/project-renv.lock', library='/usr/local/lib/R/site-library', prompt=FALSE)"
RUN tlmgr install caption framed etoolbox iftex pdflscape \
    && kpsewhich amssymb.sty \
    && kpsewhich framed.sty \
    && kpsewhich caption.sty \
    && kpsewhich pdflscape.sty
WORKDIR /project
COPY . /project
CMD ["make", "report.pdf"]
