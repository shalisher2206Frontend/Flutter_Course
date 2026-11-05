# Practice 9

## Level 1
The initial implementation is preserved in the commit named lifted.
Adding the badge total changed 2 constructors: BooksScreen (lib/books_screen.dart)
and CartBadge (lib/cart_badge.dart). The call site in lib/main.dart also changed.
Expected log count per Add: 7 lines (one BooksScreen and six rows), excluding startup.
This Level 1 count is an expectation, not a recorded device measurement.

## Model
The cart has no UI dependency: foundation.dart is its only Flutter import;
book.dart supplies the Book data type. Duplicate add returns false without notifying.
The model test verifies the two adds, duplicate rejection, removal and 3100 total.
It also verifies that items cannot be modified from outside the model.

## Provider mistakes
watch in an onPressed callback produces this assertion excerpt:
"Tried to listen to a value exposed with provider, from outside of the widget tree."
Use context.read<Cart>() in the callback instead.
read in badge build produces no error text. The value does not subscribe, so the
badge stays at its initial value until another cause rebuilds it.
These are documented behaviors, not captured failure logs in this project.

## Rebuild measurements
Measured by test/shop_test.dart with a mounted badge, excluding the initial build:
- watch on count: 3 quantity increments, pumping after each, caused 3 builds.
- select on count: 3 quantity increments caused 0 builds.
- select on count: removing the book caused 1 build.
The watch comparison uses a Builder with the same count expression. The select
measurement uses the actual CartBadge and counts its debugPrint messages.
These are automated widget-test measurements; DevTools was not used.
BookRow also selects its Added boolean, so a quantity change does not rebuild rows.

## Where does it live?
- Cart: provided, because both routes need the same shopping state.
- Search text: ephemeral, owned by BooksScreen because only that screen uses it.
- Total expanded/collapsed: ephemeral, owned by CartScreen.
- Theme mode: lifted to Shell above MaterialApp if a dark-mode switch is added.

## Validation
Formatted with dart format .; flutter analyze reports No issues found.
Three automated tests cover the model, rebuild scope, shopping actions, search,
clear cancellation and confirmation, and navigating back after removal.
Screenshots are rendered from the app in a Flutter widget test at 450 x 950.
Books shows two added books and badge 2; Cart shows quantity 2 and total 11500 tenge.
A physical device/emulator run and manual DevTools measurements remain to be done.
GitHub upload is left to the student; no remote repository was supplied.
