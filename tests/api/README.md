# API-tests

Een Postman-collectie met 4 verzoeken en 10 tests per vestiging. Newman voert de collectie uit, zonder Postman-account.
De pipeline doet dit na de stap Klaarzetten. Slaagt een test niet, dan gaat de versie niet live.

```
npm ci
npm test                                  # de versie die klaarstaat (poort 5120-5122)
npm test -- --env-var versie=0.3.12       # controleert ook het versienummer
```

`easydevops.postman_collection.json` is ook te openen in Postman (Import). `vestigingen.json` bevat de vestigingen en poorten.
