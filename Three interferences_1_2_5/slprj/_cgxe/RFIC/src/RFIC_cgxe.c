/* Include files */

#include "RFIC_cgxe.h"
#include "m_rMEOQATXH7d8JCXZCfLVrF.h"

unsigned int cgxe_RFIC_method_dispatcher(SimStruct* S, int_T method, void* data)
{
  if (ssGetChecksum0(S) == 3233807524 &&
      ssGetChecksum1(S) == 2120630448 &&
      ssGetChecksum2(S) == 479905360 &&
      ssGetChecksum3(S) == 2846061970) {
    method_dispatcher_rMEOQATXH7d8JCXZCfLVrF(S, method, data);
    return 1;
  }

  return 0;
}
