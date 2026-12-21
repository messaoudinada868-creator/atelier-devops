# atelier-devops

[![CI](https://github.com/messaoudinada868-creator/atelier-devops/actions/workflows/ci.yml/badge.svg)](https://github.com/messaoudinada868-creator/atelier-devops/actions/workflows/ci.yml)
[![Deploy](https://github.com/messaoudinada868-creator/atelier-devops/actions/workflows/deploy.yml/badge.svg)](https://github.com/messaoudinada868-creator/atelier-devops/actions/workflows/deploy.yml)

Application « Calcul de moyenne » – Atelier DevOps (CI/CD avec GitHub Actions et GitHub Pages).

- Site en ligne : https://messaoudinada868-creator.github.io/atelier-devops/
- Tests : `npm test` — Build : `npm run build`

## Docker (bonus)

```bash
docker build -t calcul-moyenne .
docker run -p 8080:80 calcul-moyenne
# puis ouvrir http://localhost:8080
```
