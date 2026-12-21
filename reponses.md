# Réponses – Atelier DevOps : intégration et déploiement continus

- **Dépôt :** https://github.com/messaoudinada868-creator/atelier-devops
- **Site en ligne :** https://messaoudinada868-creator.github.io/atelier-devops/

---

## Exercice 1 : Préparer le projet

**a) À quoi sert un test automatisé ? Que vérifie le test « mentions » ?**
Un test automatisé est un petit programme qui vérifie automatiquement qu'une partie du code donne le résultat attendu. On peut le relancer à chaque modification, sans effort humain, pour détecter tout de suite une régression (une fonctionnalité qui marchait et qui ne marche plus).
Le test « mentions » vérifie que la fonction `mention()` renvoie la bonne mention selon la moyenne : 16,5 → « Très bien », 12 → « Assez bien » (cas limite : la borne 12 est incluse), 9,99 → « Non validé » (juste sous la barre de 10).

**b) Pourquoi le dossier `dist/` est-il dans le `.gitignore` ?**
`dist/` est un dossier **généré** par `npm run build` à partir des sources. On ne versionne que les sources : le dossier peut être recréé à tout moment, le committer créerait des doublons, des conflits inutiles et un risque de publier une version périmée. C'est le pipeline qui le reconstruit sur le serveur avant le déploiement.

**c) Que fait la commande `npm run build` ?**
Elle exécute le script `build` du `package.json`, c'est-à-dire `node scripts/build.js`. Ce script supprime l'ancien dossier `dist/`, le recrée, puis y copie `index.html` et `src/notes.js`. Le résultat (`dist/`) est exactement ce qui sera publié sur GitHub Pages.

---

## Exercice 2 : Intégration continue (CI)

**a) Sur quelle machine les tests sont-ils exécutés ? Faut-il que votre PC reste allumé ?**
Sur une machine virtuelle Linux fournie par GitHub (un « runner » `ubuntu-latest`), créée pour l'occasion puis détruite. Non, notre PC peut être éteint : tout se passe sur les serveurs de GitHub.

**b) Quels sont les deux événements qui déclenchent ce pipeline ?**
1. Un `push` sur la branche `main`.
2. L'ouverture ou la mise à jour d'une `pull_request` vers `main`.

**c) Combien de temps a duré le pipeline ? Pourquoi est-ce important qu'il reste court ?**
Environ **34 secondes** pour la première exécution (et 15 s pour les suivantes). Il doit rester court pour donner un retour rapide aux développeurs : plus le retour est rapide, plus on corrige vite et moins on est tenté de contourner le pipeline. Un pipeline lent ralentit toute l'équipe (attente avant chaque fusion).

---

## Exercice 3 : Casser puis réparer le pipeline

**a) Quel test a échoué, et quelle valeur était attendue ?**
Le test **« mentions »** (ligne `assert.strictEqual(mention(12), "Assez bien")`). Avec le seuil passé à 13, `mention(12)` renvoyait **`'Passable'`** alors que la valeur attendue était **`'Assez bien'`** :

```
✖ mentions
  AssertionError [ERR_ASSERTION]: Expected values to be strictly equal:
  + 'Passable'
  - 'Assez bien'
```

**b) Le bug a pourtant été envoyé sur `main`. Quel problème cela pose-t-il pour l'équipe ?**
Le pipeline a **détecté** le bug mais ne l'a pas **empêché** : le code cassé était déjà sur `main`, la branche partagée. Tous les coéquipiers qui font `git pull` récupèrent le bug, la branche principale n'est plus « livrable », et si un déploiement automatique existait, le bug partirait en production. La solution (exercice 4) est de protéger `main` pour que rien n'y arrive sans PR validée par le pipeline.

**c) Pourquoi utiliser `git revert` plutôt que `git reset --hard` sur une branche partagée ?**
`git revert` crée un **nouveau commit** qui annule le précédent : l'historique est conservé et il suffit d'un `push` normal. `git reset --hard` **réécrit l'historique** (supprime des commits) : il faudrait un `push --force`, ce qui casse les copies locales des coéquipiers qui ont déjà récupéré ces commits et peut effacer leur travail. Sur une branche partagée, on n'efface jamais l'historique.

---

## Exercice 4 : Protéger la branche main (quality gate)

**a) Qu'est-ce qu'une quality gate ? Quelles sont les deux conditions de la vôtre ?**
Une quality gate (« porte qualité ») est un point de contrôle automatique : le code ne passe à l'étape suivante (ici la fusion dans `main`) que s'il respecte des critères définis à l'avance. Nos deux conditions :
1. La Pull Request doit être **approuvée par au moins 1 relecteur** (revue de code humaine).
2. Le **status check `tests`** (le pipeline CI) doit être **vert**.
(En plus, les `force push` sont bloqués.)

**b) Pourquoi ce mécanisme intéresse-t-il un chef de projet ?**
Il garantit que `main` est toujours dans un état stable et livrable, sans devoir tout surveiller lui-même. Il réduit les régressions et donc les retards et coûts de correction, impose une règle commune à toute l'équipe, assure une traçabilité (qui a relu, quand, quel test est passé) et rend la qualité mesurable. Le risque est maîtrisé et les livraisons deviennent prévisibles.

**c) Pourquoi faut-il ajouter le test en même temps que la fonctionnalité ?**
Pour prouver dès la PR que la fonctionnalité marche (le relecteur et le pipeline peuvent le vérifier), et pour la protéger contre les régressions futures : sans test, une modification ultérieure pourrait casser « Excellent » sans que le pipeline ne le voie. Un test écrit « plus tard » est souvent oublié ; la quality gate n'a de valeur que si les tests couvrent le code.

---

## Exercice 5 : Déploiement continu sur GitHub Pages

**Temps pour voir le changement du `<h1>` en ligne après la fusion :** environ **1 minute** (workflow Deploy ≈ 40-60 s + quelques secondes de cache). *(à ajuster avec la durée réellement observée dans l'onglet Actions)*

**a) À quoi servent les permissions `pages: write` et `id-token: write` ?**
- `pages: write` autorise le workflow à **publier** sur GitHub Pages (déployer le site).
- `id-token: write` autorise le workflow à demander un **jeton OIDC** : c'est ainsi que l'action `deploy-pages` prouve à GitHub Pages son identité (« je suis bien le workflow de ce dépôt ») de façon sécurisée, sans mot de passe ni secret stocké.
Par défaut, on donne le minimum de droits (`contents: read`) et seulement ceux nécessaires (principe du moindre privilège).

**b) Pourquoi relancer `npm test` dans ce workflow avant de déployer ?**
Pour ne **jamais déployer du code cassé** : le déploiement dépend du résultat des tests (si `npm test` échoue, le job `build` s'arrête et `deploy` ne s'exécute pas). C'est une sécurité supplémentaire : `deploy.yml` est indépendant de `ci.yml` et ne sait pas si la CI est passée ; le code fusionné peut aussi différer légèrement de celui testé dans la PR.

**c) Quelle est la différence entre ce que fait `ci.yml` et ce que fait `deploy.yml` ?**
- `ci.yml` = **intégration continue** : à chaque push sur `main` et chaque PR, il **vérifie** le code (tests + build) et donne un feu vert/rouge. Il ne publie rien.
- `deploy.yml` = **déploiement continu** : uniquement lors d'un push sur `main` (après une fusion), il teste, construit `dist/`, l'envoie comme artefact, puis le **met en ligne** sur GitHub Pages (job `deploy` qui attend `build`).

---

## Exercice 6 : Livraison continue ; ajouter une validation humaine

**a) Différence entre livraison continue et déploiement continu**
- **Livraison continue** : chaque changement est automatiquement testé, construit et **prêt** à partir en production, mais la mise en production est déclenchée par **une décision humaine** (ici, B clique sur *Review deployments > Approve*).
- **Déploiement continu** : il n'y a plus d'intervention humaine ; tout changement qui passe les tests part **automatiquement** en production.
Les deux automatisent toute la chaîne ; la seule différence est le « bouton » humain à la fin.

**b) Deux contextes où une validation humaine avant la mise en production est préférable**
1. **Applications critiques ou réglementées** : banque, santé, paiements, système de notes officiel d'une université… où une erreur coûte cher et où une validation/traçabilité est exigée.
2. **Choisir le moment de la mise en production** : éviter les périodes sensibles (soldes, période d'examens, vendredi soir), synchroniser avec une campagne marketing ou une communication aux utilisateurs, ou attendre la validation métier (recette par le client).

---

## Tableau DORA (exercice 7)

Les quatre indicateurs DORA mesurés sur notre dépôt (à compléter / mettre à jour avec vos propres valeurs) :

| Indicateur | Définition | Valeur mesurée |
|---|---|---|
| Fréquence de déploiement | Nombre de mises en production sur la période | _ déploiements (onglet Actions > Deploy) |
| Délai de mise en production (lead time) | Temps entre le commit et sa mise en ligne | ≈ _ min (ouverture PR → site à jour) |
| Taux d'échec des changements | % de changements qui provoquent un incident | 1 changement cassé / _ changements (ex. 3) |
| Temps de restauration (MTTR) | Temps pour revenir à un état sain après un incident | ≈ 2 min (revert + pipeline vert, ex. 3) |
