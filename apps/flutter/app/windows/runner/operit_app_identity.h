#ifndef RUNNER_OPERIT_APP_IDENTITY_H_
#define RUNNER_OPERIT_APP_IDENTITY_H_

#ifdef OPERIT_DEBUG_VARIANT
#define OPERIT_APP_NAME "Operit AAAOP Debug"
#define OPERIT_APP_USER_MODEL_ID "app.operit0119.operit2.debug"
#define OPERIT_URI_SCHEME "operit2-operit0119-debug"
#define OPERIT_PLUGIN_SDK_INSTANCE "operit0119-debug"
#define OPERIT_DEBUG_ENV_VALUE "1"
#else
#define OPERIT_APP_NAME "Operit AAAOP"
#define OPERIT_APP_USER_MODEL_ID "app.operit0119.operit2"
#define OPERIT_URI_SCHEME "operit2-operit0119"
#define OPERIT_PLUGIN_SDK_INSTANCE "operit0119"
#define OPERIT_DEBUG_ENV_VALUE "0"
#endif

#define OPERIT_WIDEN_LITERAL(value) L##value
#define OPERIT_WIDEN(value) OPERIT_WIDEN_LITERAL(value)

#endif
