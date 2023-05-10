#include <iostream>

std::thread lambda_thread([]
                          { gvar = 1; });
