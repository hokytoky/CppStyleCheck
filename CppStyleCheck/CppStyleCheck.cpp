#include <iostream>

using namespace std;

int main() {
  float factor = 0.1;
  while (factor < 0.5f) {
    factor += 0.1f;
  }
  cout << factor << endl;
  return 0;
}
