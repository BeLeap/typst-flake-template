{
  description = "Simple typst template";

  outputs = _: {
    templates = {
      default = {
        path = ./template;
        description = "Simple typst template";
      };
    };
  };
}
