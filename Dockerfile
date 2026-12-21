# Étape 1 : tester et construire le site
FROM node:22-alpine AS build
WORKDIR /app
COPY . .
RUN npm test && npm run build

# Étape 2 : servir le dossier dist/ avec nginx
FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
