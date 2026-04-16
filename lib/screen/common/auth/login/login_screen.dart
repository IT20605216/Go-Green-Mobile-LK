import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gogreen/core/constants/constants.dart';
import 'package:gogreen/core/services/internet_provider.dart';
import 'package:gogreen/core/services/sign_in_provider.dart';
import 'package:gogreen/screen/common/nav/nav.dart';
import 'package:gogreen/core/services/helper.dart';
import 'package:gogreen/screen/common/auth/authentication_bloc.dart';
import 'package:gogreen/screen/common/auth/login/login_bloc.dart';
import 'package:gogreen/screen/common/auth/resetPasswordScreen/reset_password_screen.dart';
import 'package:gogreen/screen/common/auth/signUp/sign_up_screen.dart';
import 'package:gogreen/screen/common/loading_cubit.dart';
import 'package:gogreen/core/utils/next_screen.dart';
import 'package:gogreen/core/utils/snack_bar.dart';
import 'package:easy_loading_button/easy_loading_button.dart';
import 'package:the_apple_sign_in/the_apple_sign_in.dart' as apple;

class LoginScreen extends StatefulWidget {
  final DateTime? selectedTime;
  const LoginScreen({Key? key, this.selectedTime}) : super(key: key);
  static String routeName = '/LoginScreen';
  @override
  State createState() {
    return _LoginScreen();
  }
}

class _LoginScreen extends State<LoginScreen> {
  final GlobalKey<FormState> _key = GlobalKey();
  AutovalidateMode _validate = AutovalidateMode.disabled;
  String? email, password;
  // Define global keys for the scaffold and button controllers
  final GlobalKey _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (context) => LoginBloc(),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            iconTheme: IconThemeData(
                color: isDarkMode(context) ? Colors.white : Colors.black),
            elevation: 0.0,
          ),
          body: MultiBlocListener(
            listeners: [
              BlocListener<AuthenticationBloc, AuthenticationState>(
                listener: (context, state) async {
                  await context.read<LoadingCubit>().hideLoading();
                  if (state.authState == AuthState.authenticated) {
                    if (!mounted) return;
                    pushAndRemoveUntil(context, const Nav(), false);
                  } else {
                    if (!mounted) return;
                    showSnackBar(context,
                        state.message ?? 'Couldn\'t login, Please try again.');
                  }
                },
              ),
              BlocListener<LoginBloc, LoginState>(
                listener: (context, state) async {
                  if (state is ValidLoginFields) {
                    await context.read<LoadingCubit>().showLoading(
                        context, 'Logging in, Please wait...', false);
                    if (!mounted) return;
                    context.read<AuthenticationBloc>().add(
                          LoginWithEmailAndPasswordEvent(
                            email: email!,
                            password: password!,
                          ),
                        );
                  }
                },
              ),
            ],
            child: BlocBuilder<LoginBloc, LoginState>(
              buildWhen: (old, current) =>
                  current is LoginFailureState && old != current,
              builder: (context, state) {
                if (state is LoginFailureState) {
                  _validate = AutovalidateMode.onUserInteraction;
                }
                return Form(
                  key: _key,
                  autovalidateMode: _validate,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Image.asset(
                        //   'assets/images/welcome_image.png',
                        //   width: 100.0,
                        //   height: 100.0,
                        //   fit: BoxFit.cover,
                        // ),
                        // const SizedBox(height: 24),
                        const Text(
                          'Welcome to GoGreen!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(colorPrimary),
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Turn your smartphone into a tool for environmental change and help create cleaner, greener neighborhoods today!',
                          style: TextStyle(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: TextFormField(
                              textAlignVertical: TextAlignVertical.center,
                              textInputAction: TextInputAction.next,
                              validator: validateEmail,
                              onSaved: (String? val) {
                                email = val;
                              },
                              style: const TextStyle(fontSize: 15.0),
                              keyboardType: TextInputType.emailAddress,
                              cursorColor: const Color(colorPrimary),
                              decoration: getInputDecoration(
                                  hint: 'Email Address',
                                  darkMode: isDarkMode(context),
                                  errorColor:
                                      Theme.of(context).colorScheme.error)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: TextFormField(
                              textAlignVertical: TextAlignVertical.center,
                              obscureText: true,
                              validator: validatePassword,
                              onSaved: (String? val) {
                                password = val;
                              },
                              onFieldSubmitted: (password) => context
                                  .read<LoginBloc>()
                                  .add(ValidateLoginFieldsEvent(_key)),
                              textInputAction: TextInputAction.done,
                              style: const TextStyle(fontSize: 15.0),
                              cursorColor: const Color(colorPrimary),
                              decoration: getInputDecoration(
                                  hint: 'Password',
                                  darkMode: isDarkMode(context),
                                  errorColor:
                                      Theme.of(context).colorScheme.error)),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              fixedSize: Size.fromWidth(
                                  MediaQuery.of(context).size.width / 1.5),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: const Color(colorPrimary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50.0),
                                side: const BorderSide(
                                  color: Color(colorPrimary),
                                ),
                              ),
                            ),
                            child: const Wrap(
                              children: [
                                Icon(
                                  Icons.login,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                SizedBox(
                                  width: 20,
                                ),
                                Text("Login",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                            onPressed: () => context
                                .read<LoginBloc>()
                                .add(ValidateLoginFieldsEvent(_key)),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(
                              20.0), // Adjust the padding value as needed
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Divider(
                                  color: Colors.grey, // Set divider color
                                  thickness: 1, // Set thickness of the divider
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal:
                                        10), // Horizontal padding around the text
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    color: Colors.grey, // Set text color
                                    fontWeight:
                                        FontWeight.bold, // Set font weight
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: Colors.grey, // Set divider color
                                  thickness: 1, // Set thickness of the divider
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            EasyButton(
                              type: EasyButtonType.elevated,
                              idleStateWidget: const Wrap(
                                children: [
                                  Icon(
                                    FontAwesomeIcons.google,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 15),
                                  Text(
                                    "Continue with Google",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              loadingStateWidget:
                                  const CircularProgressIndicator(
                                strokeWidth: 3.0,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                              useWidthAnimation: true,
                              useEqualLoadingStateWidgetDimension: true,
                              width: MediaQuery.of(context).size.width * 0.80,
                              height: 50,
                              borderRadius: 25,
                              elevation: 0,
                              contentGap: 15,
                              buttonColor: const Color(colorPrimary),
                              onPressed: () async {
                                await handleGoogleSignIn();
                              },
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                fixedSize: Size.fromWidth(
                                    MediaQuery.of(context).size.width / 1.5),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                backgroundColor: const Color(colorPrimary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50.0),
                                  side: const BorderSide(
                                      color: Color(colorPrimary)),
                                ),
                              ),
                              child: const Wrap(
                                children: [
                                  Icon(
                                    Icons.email,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 20),
                                  Text("Continue with email",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                              onPressed: () {
                                nextScreenReplace(
                                    context, const SignUpScreen());
                              }),
                        ),
                        FutureBuilder<bool>(
                          future: apple.TheAppleSignIn.isAvailable(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const CircularProgressIndicator.adaptive();
                            }
                            if (!snapshot.hasData || (snapshot.data != true)) {
                              return Container();
                            } else {
                              return Padding(
                                padding: const EdgeInsets.only(
                                    right: 40.0, left: 40.0, bottom: 20),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width /
                                              1.5),
                                  child: apple.AppleSignInButton(
                                      cornerRadius: 25.0,
                                      type: apple.ButtonType.signIn,
                                      style: isDarkMode(context)
                                          ? apple.ButtonStyle.white
                                          : apple.ButtonStyle.black,
                                      onPressed: () async {
                                        await context
                                            .read<LoadingCubit>()
                                            .showLoading(
                                                context,
                                                'Logging in, Please wait...',
                                                false);
                                        if (!mounted) return;
                                        context
                                            .read<AuthenticationBloc>()
                                            .add(LoginWithAppleEvent());
                                      }),
                                ),
                              );
                            }
                          },
                        ),
                        const Padding(
                          padding: EdgeInsets.all(
                              20.0), // Adjust the padding value as needed
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Divider(
                                  color: Colors.grey, // Set divider color
                                  thickness: 1, // Set thickness of the divider
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal:
                                        10), // Horizontal padding around the text
                                child: Text(
                                  'OR',
                                  style: TextStyle(
                                    color: Colors.grey, // Set text color
                                    fontWeight:
                                        FontWeight.bold, // Set font weight
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: Colors.grey, // Set divider color
                                  thickness: 1, // Set thickness of the divider
                                ),
                              ),
                            ],
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                              maxWidth: 720, minWidth: 200),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 16, right: 24),
                            child: Align(
                              alignment: Alignment.center,
                              child: GestureDetector(
                                onTap: () =>
                                    push(context, const ResetPasswordScreen()),
                                child: const Wrap(
                                  children: [
                                    Icon(
                                      FontAwesomeIcons.search,
                                      size: 20,
                                      color: Color(colorPrimary),
                                    ),
                                    SizedBox(
                                      width: 15,
                                    ),
                                    Text("Find my account",
                                        style: TextStyle(
                                            color: Color(colorPrimary),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        const Padding(
                          padding: EdgeInsets.all(
                              20.0), // Adjust the padding value as needed
                          child: Text(
                            'No worries! Just head to the Find my account Screen, enter your email, and follow the instructions we\'ll send to you. It\'s quick and easy, ensuring you can regain access to your account in no time!',
                            style: TextStyle(fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      }),
    );
  }

  Future<void> handleGoogleSignIn() async {
    final sp = context.read<SignInProvider>();
    final ip = context.read<InternetProvider>();
    await ip.checkInternetConnection();

    if (ip.hasInternet == false) {
      openSnackbar(context, "Check your Internet connection", Colors.red);
    } else {
      try {
        await sp.signInWithGoogle();
        if (sp.hasError == true) {
          openSnackbar(context, sp.errorCode.toString(), Colors.red);
        } else {
          bool userExists = await sp.checkUserExists();
          if (userExists) {
            await sp.getUserDataFromFirestore(sp.uid);
            await sp.saveDataToSharedPreferences();
            await sp.setSignIn();
            handleAfterSignIn();
          } else {
            final DateTime selectedTime = widget.selectedTime ?? DateTime(2000, 1, 1);
            await sp.saveDataToFirestore(selectedTime);
            await sp.saveDataToSharedPreferences();
            await sp.setSignIn();
            handleAfterSignIn();
          }
        }
      } catch (e) {
        openSnackbar(context, "An error occurred: $e", Colors.red);
      }
    }
  }

  handleAfterSignIn() {
    Future.delayed(const Duration(milliseconds: 1000)).then((value) {
      nextScreenReplace(context, const Nav());
    });
  }
}
