// Bilerek hatali ornek: yalnizca kurallari denemek icin.
export function Comment({ body }) {
  // ruleid: oss-js-react-xss
  return <div dangerouslySetInnerHTML={{ __html: body }} />;
}

export function SafeComment({ body }) {
  // ok: oss-js-react-xss
  return <div>{body}</div>;
}
