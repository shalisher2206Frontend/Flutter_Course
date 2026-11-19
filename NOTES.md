# Practice 11 notes

## API responses

| Request | Status | Response |
| --- | --- | --- |
| GET /users | 200 | JSON array of 10 users |
| GET /users/1 | 200 | One JSON object |
| GET /users/999 | 404 | Empty JSON object, according to the practice handout |
| GET /users?id=3 | 200 expected | Array containing the user with ID 3 |
| POST /users | 201 expected | Echoes the fields sent and assigns ID 11 |

The public GET responses for the list and user 1 have content type `application/json`. Send `Content-Type: application/json` with POST. POST is simulated, so a refresh reloads the original users.

[Users endpoint](https://jsonplaceholder.typicode.com/users) · [User 1](https://jsonplaceholder.typicode.com/users/1) · [JSONPlaceholder guide](https://jsonplaceholder.typicode.com/guide/)

## User

| Field | JSON type | Dart type | Nullable? |
| --- | --- | --- | --- |
| id | Integer | int | No |
| name | String | String | No |
| username | String | String | No |
| email | String | String | No |
| address | Object | Address | No |
| phone | String | String | No |
| website | String | String? | Yes, also accepts an absent field |
| company | Object | Record with name and catchPhrase | No |

## Address

| Field | JSON type | Dart type | Nullable? |
| --- | --- | --- | --- |
| street | String | String | No |
| suite | String | String | No |
| city | String | String | No |
| zipcode | String | String | No |
| geo | Object | Geo | No |

## Address geo

| Field | JSON type | Dart type | Nullable? |
| --- | --- | --- | --- |
| lat | Numeric string | double | No |
| lng | Numeric string | double | No |

## Company

| Field | JSON type | Dart type | Nullable? |
| --- | --- | --- | --- |
| name | String | String | No |
| catchPhrase | String | String | No |
| bs | String | String | No |

`address` and `company` are nested inside user. `geo` is nested inside `address`. The sample includes every field. The Dart model accepts missing or null `website`.

## Device checks

| Test | Observed time | Expected result |
| --- | --- | --- |
| Airplane mode, then pull to refresh | Pending | Offline view, usually within 1 second |
| Wi-Fi connected without internet, then pull to refresh | Pending | Offline view after the 10-second timeout if the request stalls |

In DevTools → Network, save the timed-out `/users` row as `screenshot_timeout.png`. Reconnect and tap Retry. Open the body on the successful 200 row and save `screenshot_200.png`. Save a new user and check for one POST with status 201.
