class API{
  //static const hostConnect = "http://192.168.200.57/your_doctors_api"; //Xamp Server
  static const hostConnect = "http://173.201.190.14/your_doctors_api";//Cpanel Server
  static const hostConnectUser = "$hostConnect/user";

  //Signup User
  static const validateEmail = "$hostConnect/user/validate_email.php";
  static const signUp = "$hostConnect/user/signup.php";
  static const login = "$hostConnect/user/login.php";
  static const patientAppointment = "$hostConnect/patients/patient_apt_create.php";
}