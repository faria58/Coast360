abstract interface class Usecase<R, Params> {
  const Usecase();

  R call(Params params);
}

class NoParams {
  const NoParams();
}
